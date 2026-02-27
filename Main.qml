pragma ComponentBehavior: Bound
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
        root.gameOver = true
        gameTimer.stop()
        if (root.score > root.highScore) {
            root.highScore = root.score
            scoreSettings.highScore = root.highScore
        }
    }

    function isOpposite(a, b) {
        return (a === "up" && b === "down")
            || (a === "down" && b === "up")
            || (a === "left" && b === "right")
            || (a === "right" && b === "left")
    }

    function snakeContains(x, y) {
        for (let i = 0; i < root.snake.length; ++i) {
            if (root.snake[i].x === x && root.snake[i].y === y) {
                return true
            }
        }
        return false
    }

    function placeFood() {
        let attempts = 0
        while (attempts < 1000) {
            const fx = Math.floor(Math.random() * root.columns)
            const fy = Math.floor(Math.random() * root.rows)
            if (!root.snakeContains(fx, fy)) {
                root.food = { x: fx, y: fy }
                return
            }
            attempts += 1
        }
    }

    function resetGame() {
        const startX = Math.floor(root.columns / 2)
        const startY = Math.floor(root.rows / 2)

        root.snake = [
            { x: startX, y: startY },
            { x: startX - 1, y: startY },
            { x: startX - 2, y: startY }
        ]

        root.direction = "right"
        root.queuedDirection = "right"
        root.score = 0
        root.gameOver = false
        root.paused = false
        root.placeFood()
        gameTimer.start()
        board.forceActiveFocus()
    }

    function step() {
        if (root.gameOver || root.paused) {
            return
        }

        if (!root.isOpposite(root.direction, root.queuedDirection)) {
            root.direction = root.queuedDirection
        }

        const head = root.snake[0]
        let nextX = head.x
        let nextY = head.y

        if (root.direction === "up") {
            nextY -= 1
        } else if (root.direction === "down") {
            nextY += 1
        } else if (root.direction === "left") {
            nextX -= 1
        } else if (root.direction === "right") {
            nextX += 1
        }

        const ateFood = nextX === root.food.x && nextY === root.food.y
        const outOfBounds = nextX < 0 || nextX >= root.columns || nextY < 0 || nextY >= root.rows
        if (outOfBounds) {
            root.endGame()
            return
        }

        const collisionSegments = ateFood ? root.snake.length : root.snake.length - 1
        for (let i = 0; i < collisionSegments; ++i) {
            if (root.snake[i].x === nextX && root.snake[i].y === nextY) {
                root.endGame()
                return
            }
        }

        const newSnake = root.snake.slice(0)
        newSnake.unshift({ x: nextX, y: nextY })

        if (ateFood) {
            root.score += 1
            root.snake = newSnake
            root.placeFood()
        } else {
            newSnake.pop()
            root.snake = newSnake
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
        width: root.columns * root.cellSize
        height: root.rows * root.cellSize
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        radius: 10
        color: root.boardColor
        border.width: 2
        border.color: root.boardBorderColor
        focus: true

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Up || event.key === Qt.Key_W) {
                root.queuedDirection = "up"
            } else if (event.key === Qt.Key_Down || event.key === Qt.Key_S) {
                root.queuedDirection = "down"
            } else if (event.key === Qt.Key_Left || event.key === Qt.Key_A) {
                root.queuedDirection = "left"
            } else if (event.key === Qt.Key_Right || event.key === Qt.Key_D) {
                root.queuedDirection = "right"
            } else if (event.key === Qt.Key_P && !root.gameOver) {
                root.paused = !root.paused
            } else if ((event.key === Qt.Key_R || event.key === Qt.Key_Space) && root.gameOver) {
                root.resetGame()
            }

            event.accepted = true
        }

        Repeater {
            model: root.rows + 1
            delegate: Rectangle {
                required property int index
                x: 0
                y: index * root.cellSize
                width: board.width
                height: 1
                color: "#262d3b"
                visible: index < root.rows
                opacity: 0.65
            }
        }

        Repeater {
            model: root.columns + 1
            delegate: Rectangle {
                required property int index
                x: index * root.cellSize
                y: 0
                width: 1
                height: board.height
                color: "#262d3b"
                visible: index < root.columns
                opacity: 0.65
            }
        }

        Rectangle {
            x: root.food.x * root.cellSize + 3
            y: root.food.y * root.cellSize + 3
            width: root.cellSize - 6
            height: root.cellSize - 6
            radius: 6
            color: root.foodColor
        }

        Repeater {
            model: root.snake.length
            delegate: Rectangle {
                required property int index
                property var segment: root.snake[index]

                x: segment.x * root.cellSize + 2
                y: segment.y * root.cellSize + 2
                width: root.cellSize - 4
                height: root.cellSize - 4
                radius: index === 0 ? 8 : 5
                color: index === 0 ? root.snakeHeadColor : root.snakeBodyColor
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: root.paused ? 0.35 : 0
            visible: root.paused
        }

        Text {
            anchors.centerIn: parent
            visible: root.paused
            text: "Paused"
            color: "#eef4ff"
            font.pixelSize: 40
            font.bold: true
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: root.gameOver ? 0.6 : 0
            visible: root.gameOver
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            visible: root.gameOver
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
        text: "Score: " + root.score + "    High: " + root.highScore
    }

    Text {
        anchors.horizontalCenter: board.horizontalCenter
        anchors.top: board.bottom
        anchors.topMargin: 14
        color: "#a9b6ca"
        font.pixelSize: 16
        text: "Arrow keys / WASD to move, P to pause"
    }

    Component.onCompleted: root.resetGame()
}
