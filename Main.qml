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

    property bool twoPlayers: false

    property var snake1: []
    property var snake2: []
    property var food: ({ x: 0, y: 0 })

    property string direction1: "right"
    property string queuedDirection1: "right"
    property string direction2: "left"
    property string queuedDirection2: "left"

    property int score1: 0
    property int score2: 0
    property int highScore: scoreSettings.highScore

    property bool gameOver: false
    property bool paused: false
    property string gameOverText: "Game Over"

    readonly property color boardColor: "#202530"
    readonly property color boardBorderColor: "#353d50"
    readonly property color foodColor: "#ff5a5a"
    readonly property color snake1HeadColor: "#a7e64a"
    readonly property color snake1BodyColor: "#78bf39"
    readonly property color snake2HeadColor: "#59ccff"
    readonly property color snake2BodyColor: "#2d9fd6"

    Settings {
        id: scoreSettings
        category: "scores"
        property int highScore: 0
    }

    function isOpposite(a, b) {
        return (a === "up" && b === "down")
            || (a === "down" && b === "up")
            || (a === "left" && b === "right")
            || (a === "right" && b === "left")
    }

    function nextHead(head, direction) {
        let nextX = head.x
        let nextY = head.y

        if (direction === "up") {
            nextY -= 1
        } else if (direction === "down") {
            nextY += 1
        } else if (direction === "left") {
            nextX -= 1
        } else if (direction === "right") {
            nextX += 1
        }

        return { x: nextX, y: nextY }
    }

    function collidesWithSnake(snake, x, y, includeTail) {
        const limit = includeTail ? snake.length : snake.length - 1
        for (let i = 0; i < limit; ++i) {
            if (snake[i].x === x && snake[i].y === y) {
                return true
            }
        }
        return false
    }

    function occupiedByAnySnake(x, y) {
        if (root.collidesWithSnake(root.snake1, x, y, true)) {
            return true
        }
        if (root.twoPlayers && root.collidesWithSnake(root.snake2, x, y, true)) {
            return true
        }
        return false
    }

    function placeFood() {
        let attempts = 0
        while (attempts < 1000) {
            const fx = Math.floor(Math.random() * root.columns)
            const fy = Math.floor(Math.random() * root.rows)
            if (!root.occupiedByAnySnake(fx, fy)) {
                root.food = { x: fx, y: fy }
                return
            }
            attempts += 1
        }
    }

    function endGame(message) {
        root.gameOver = true
        root.gameOverText = message
        gameTimer.stop()

        const bestScore = Math.max(root.score1, root.score2)
        if (bestScore > root.highScore) {
            root.highScore = bestScore
            scoreSettings.highScore = root.highScore
        }
    }

    function resetGame() {
        const centerX = Math.floor(root.columns / 2)
        const centerY = Math.floor(root.rows / 2)

        root.snake1 = [
            { x: centerX + 4, y: centerY },
            { x: centerX + 5, y: centerY },
            { x: centerX + 6, y: centerY }
        ]

        if (root.twoPlayers) {
            root.snake2 = [
                { x: centerX - 4, y: centerY },
                { x: centerX - 5, y: centerY },
                { x: centerX - 6, y: centerY }
            ]
        } else {
            root.snake2 = []
        }

        root.direction1 = "left"
        root.queuedDirection1 = "left"
        root.direction2 = "right"
        root.queuedDirection2 = "right"

        root.score1 = 0
        root.score2 = 0
        root.gameOver = false
        root.paused = false
        root.gameOverText = "Game Over"

        root.placeFood()
        gameTimer.start()
        board.forceActiveFocus()
    }

    function step() {
        if (root.gameOver || root.paused) {
            return
        }

        if (!root.isOpposite(root.direction1, root.queuedDirection1)) {
            root.direction1 = root.queuedDirection1
        }
        if (root.twoPlayers && !root.isOpposite(root.direction2, root.queuedDirection2)) {
            root.direction2 = root.queuedDirection2
        }

        const head1 = root.snake1[0]
        const next1 = root.nextHead(head1, root.direction1)
        const ate1 = next1.x === root.food.x && next1.y === root.food.y

        let next2 = ({ x: -1, y: -1 })
        let ate2 = false
        if (root.twoPlayers) {
            const head2 = root.snake2[0]
            next2 = root.nextHead(head2, root.direction2)
            ate2 = next2.x === root.food.x && next2.y === root.food.y
        }

        let dead1 = next1.x < 0 || next1.x >= root.columns || next1.y < 0 || next1.y >= root.rows
        let dead2 = false

        if (root.twoPlayers) {
            dead2 = next2.x < 0 || next2.x >= root.columns || next2.y < 0 || next2.y >= root.rows
        }

        if (!dead1) {
            if (root.collidesWithSnake(root.snake1, next1.x, next1.y, ate1)) {
                dead1 = true
            }
            if (root.twoPlayers && root.collidesWithSnake(root.snake2, next1.x, next1.y, ate2)) {
                dead1 = true
            }
        }

        if (root.twoPlayers && !dead2) {
            if (root.collidesWithSnake(root.snake2, next2.x, next2.y, ate2)) {
                dead2 = true
            }
            if (root.collidesWithSnake(root.snake1, next2.x, next2.y, ate1)) {
                dead2 = true
            }
        }

        if (root.twoPlayers) {
            const headsSameCell = next1.x === next2.x && next1.y === next2.y
            const headsCrossed = next1.x === root.snake2[0].x && next1.y === root.snake2[0].y
                && next2.x === root.snake1[0].x && next2.y === root.snake1[0].y
            if (headsSameCell || headsCrossed) {
                dead1 = true
                dead2 = true
            }
        }

        if (dead1 || dead2) {
            if (root.twoPlayers) {
                if (dead1 && dead2) {
                    root.endGame("Draw\nPress R or Space to restart")
                } else if (dead1) {
                    root.endGame("Player 2 wins\nPress R or Space to restart")
                } else {
                    root.endGame("Player 1 wins\nPress R or Space to restart")
                }
            } else {
                root.endGame("Game Over\nPress R or Space to restart")
            }
            return
        }

        const newSnake1 = root.snake1.slice(0)
        newSnake1.unshift(next1)
        if (!ate1) {
            newSnake1.pop()
        }
        root.snake1 = newSnake1

        if (root.twoPlayers) {
            const newSnake2 = root.snake2.slice(0)
            newSnake2.unshift(next2)
            if (!ate2) {
                newSnake2.pop()
            }
            root.snake2 = newSnake2
        }

        let consumedFood = false
        if (ate1) {
            root.score1 += 1
            consumedFood = true
        }
        if (root.twoPlayers && ate2) {
            root.score2 += 1
            consumedFood = true
        }
        if (consumedFood) {
            root.placeFood()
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
            if (event.key === Qt.Key_Up) {
                root.queuedDirection1 = "up"
            } else if (event.key === Qt.Key_Down) {
                root.queuedDirection1 = "down"
            } else if (event.key === Qt.Key_Left) {
                root.queuedDirection1 = "left"
            } else if (event.key === Qt.Key_Right) {
                root.queuedDirection1 = "right"
            } else if (root.twoPlayers && (event.key === Qt.Key_W)) {
                root.queuedDirection2 = "up"
            } else if (root.twoPlayers && (event.key === Qt.Key_S)) {
                root.queuedDirection2 = "down"
            } else if (root.twoPlayers && (event.key === Qt.Key_A)) {
                root.queuedDirection2 = "left"
            } else if (root.twoPlayers && (event.key === Qt.Key_D)) {
                root.queuedDirection2 = "right"
            } else if (event.key === Qt.Key_P && !root.gameOver) {
                root.paused = !root.paused
            } else if (event.key === Qt.Key_1) {
                root.twoPlayers = false
                root.resetGame()
            } else if (event.key === Qt.Key_2) {
                root.twoPlayers = true
                root.resetGame()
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
            model: root.snake1.length
            delegate: Rectangle {
                required property int index
                property var segment: root.snake1[index]

                x: segment.x * root.cellSize + 2
                y: segment.y * root.cellSize + 2
                width: root.cellSize - 4
                height: root.cellSize - 4
                radius: index === 0 ? 8 : 5
                color: index === 0 ? root.snake1HeadColor : root.snake1BodyColor
            }
        }

        Repeater {
            model: root.twoPlayers ? root.snake2.length : 0
            delegate: Rectangle {
                required property int index
                property var segment: root.snake2[index]

                x: segment.x * root.cellSize + 2
                y: segment.y * root.cellSize + 2
                width: root.cellSize - 4
                height: root.cellSize - 4
                radius: index === 0 ? 8 : 5
                color: index === 0 ? root.snake2HeadColor : root.snake2BodyColor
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
            text: root.gameOverText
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
        text: root.twoPlayers
            ? "P1: " + root.score1 + "   P2: " + root.score2 + "   High: " + root.highScore
            : "Score: " + root.score1 + "   High: " + root.highScore
    }

    Text {
        anchors.horizontalCenter: board.horizontalCenter
        anchors.top: board.bottom
        anchors.topMargin: 14
        color: "#a9b6ca"
        font.pixelSize: 16
        text: root.twoPlayers
            ? "P1: Arrows, P2: WASD, P pause, 1/2 switch mode"
            : "Arrows to move, P pause, 1/2 switch mode"
    }

    Component.onCompleted: root.resetGame()
}
