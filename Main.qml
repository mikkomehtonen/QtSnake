import QtQuick
import QtCore

Window {
    id: root
    width: 800
    height: 640
    visible: true
    color: "#17191f"
    title: qsTr("Qt Snake")

    property int columns: 24
    property int rows: 18
    property int cellSize: 28

    property var snake: []
    property var food: ({ x: 0, y: 0 })
    property string direction: "right"
    property string queuedDirection: "right"

    property int score: 0
    property int highScore: scoreSettings.highScore
    property bool gameOver: false
    property bool paused: false

    readonly property color boardColor: "#202530"
    readonly property color boardBorderColor: "#353d50"
    readonly property color snakeHeadColor: "#a7e64a"
    readonly property color snakeBodyColor: "#78bf39"
    readonly property color foodColor: "#ff5a5a"

    Settings {
        id: scoreSettings
        category: "scores"
        property int highScore: 0
    }

    function endGame() {
        gameOver = true
        gameTimer.stop()
        if (score > highScore) {
            highScore = score
            scoreSettings.highScore = highScore
        }
    }

    function isOpposite(a, b) {
        return (a === "up" && b === "down")
            || (a === "down" && b === "up")
            || (a === "left" && b === "right")
            || (a === "right" && b === "left")
    }

    function snakeContains(x, y) {
        for (let i = 0; i < snake.length; ++i) {
            if (snake[i].x === x && snake[i].y === y)
                return true
        }
        return false
    }

    function placeFood() {
        let attempts = 0
        while (attempts < 1000) {
            const fx = Math.floor(Math.random() * columns)
            const fy = Math.floor(Math.random() * rows)
            if (!snakeContains(fx, fy)) {
                food = { x: fx, y: fy }
                return
            }
            attempts += 1
        }
    }

    function resetGame() {
        const startX = Math.floor(columns / 2)
        const startY = Math.floor(rows / 2)

        snake = [
            { x: startX, y: startY },
            { x: startX - 1, y: startY },
            { x: startX - 2, y: startY }
        ]

        direction = "right"
        queuedDirection = "right"
        score = 0
        gameOver = false
        paused = false
        placeFood()
        gameTimer.start()
        board.forceActiveFocus()
    }

    function step() {
        if (gameOver || paused)
            return

        if (!isOpposite(direction, queuedDirection))
            direction = queuedDirection

        const head = snake[0]
        let nextX = head.x
        let nextY = head.y

        if (direction === "up")
            nextY -= 1
        else if (direction === "down")
            nextY += 1
        else if (direction === "left")
            nextX -= 1
        else if (direction === "right")
            nextX += 1

        const ateFood = nextX === food.x && nextY === food.y
        const outOfBounds = nextX < 0 || nextX >= columns || nextY < 0 || nextY >= rows
        if (outOfBounds) {
            endGame()
            return
        }

        const collisionSegments = ateFood ? snake.length : snake.length - 1
        for (let i = 0; i < collisionSegments; ++i) {
            if (snake[i].x === nextX && snake[i].y === nextY) {
                endGame()
                return
            }
        }

        const newSnake = snake.slice(0)
        newSnake.unshift({ x: nextX, y: nextY })

        if (ateFood) {
            score += 1
            snake = newSnake
            placeFood()
        } else {
            newSnake.pop()
            snake = newSnake
        }
    }

    Timer {
        id: gameTimer
        interval: 130
        repeat: true
        running: false
        onTriggered: root.step()
    }

    Rectangle {
        id: board
        width: columns * cellSize
        height: rows * cellSize
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        radius: 10
        color: boardColor
        border.width: 2
        border.color: boardBorderColor
        focus: true

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Up || event.key === Qt.Key_W)
                queuedDirection = "up"
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_S)
                queuedDirection = "down"
            else if (event.key === Qt.Key_Left || event.key === Qt.Key_A)
                queuedDirection = "left"
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_D)
                queuedDirection = "right"
            else if (event.key === Qt.Key_P && !gameOver)
                paused = !paused
            else if ((event.key === Qt.Key_R || event.key === Qt.Key_Space) && gameOver)
                resetGame()

            event.accepted = true
        }

        Repeater {
            model: rows + 1
            delegate: Rectangle {
                x: 0
                y: index * cellSize
                width: board.width
                height: 1
                color: "#262d3b"
                visible: index < rows
                opacity: 0.65
            }
        }

        Repeater {
            model: columns + 1
            delegate: Rectangle {
                x: index * cellSize
                y: 0
                width: 1
                height: board.height
                color: "#262d3b"
                visible: index < columns
                opacity: 0.65
            }
        }

        Rectangle {
            x: food.x * cellSize + 3
            y: food.y * cellSize + 3
            width: cellSize - 6
            height: cellSize - 6
            radius: 6
            color: foodColor
        }

        Repeater {
            model: snake.length
            delegate: Rectangle {
                required property int index
                property var segment: snake[index]

                x: segment.x * cellSize + 2
                y: segment.y * cellSize + 2
                width: cellSize - 4
                height: cellSize - 4
                radius: index === 0 ? 8 : 5
                color: index === 0 ? snakeHeadColor : snakeBodyColor
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: paused ? 0.35 : 0
            visible: paused
        }

        Text {
            anchors.centerIn: parent
            visible: paused
            text: "Paused"
            color: "#eef4ff"
            font.pixelSize: 40
            font.bold: true
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: gameOver ? 0.6 : 0
            visible: gameOver
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            visible: gameOver
            text: "Game Over\nPress R or Space to restart"
            color: "#f4f8ff"
            font.pixelSize: 30
            font.bold: true
        }
    }

    Text {
        anchors.top: board.top
        anchors.bottomMargin: 14
        anchors.horizontalCenter: board.horizontalCenter
        y: board.y - height - 14
        color: "#dbe3f0"
        font.pixelSize: 24
        font.bold: true
        text: "Score: " + score + "    High: " + highScore
    }

    Text {
        anchors.horizontalCenter: board.horizontalCenter
        anchors.top: board.bottom
        anchors.topMargin: 14
        color: "#a9b6ca"
        font.pixelSize: 16
        text: "Arrow keys / WASD to move, P to pause"
    }

    Component.onCompleted: resetGame()
}
