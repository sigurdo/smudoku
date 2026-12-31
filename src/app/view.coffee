_       = require 'lodash'
h       = require 'virtual-dom/h'
State   = require './state.coffee'
Events  = require './events.coffee'
History = require './history.coffee'
Board   = require './board.coffee'
Timer   = require './timer.coffee'
Theme   = require './theme.coffee'

registerEvents = () ->
  Events.addHandler "game:num", (e) ->
    n = e.value
    si = State.selected
    board = State.board
    if si? and not (si in State.lockedSquares)
      if n in board[si]
        board[si] = if e.all then "" else board[si].replace(n, "")
      else
        board[si] = if e.all then "123456789" else board[si] + n

  Events.addHandler "game:square", (e) ->
    si = e.value
    State.selected = if State.selected is si then null else si

  Events.addHandler "game:clear", ->
    State.board = ("" for [0..80])
    State.lockedSquares = []
    Timer.reset()

  Events.addHandler "game:new", ->
    min = State.squaresToGenerate
    max = State.squaresToGenerate + 5
    State.board = Board.generateNew(min, max)
    State.lockedSquares = (i for v, i in State.board when v.length == 1)
    Timer.reset()

  Events.addHandler "game:solve", ->
    solved = Board.solve(State.board)
    if not solved then return # the board contains a conflict, so leave it as it is
    State.board = solved
    State.lockedSquares = (i for v, i in State.board when v.length == 1)
    Timer.reset()

  Events.addHandler "game:undo", -> History.undo()
  Events.addHandler "game:redo", -> History.redo()
  Events.addHandler "game:undoAll", -> History.undoAll()
  Events.addHandler "game:redoAll", -> History.redoAll()
  Events.addHandler "game:toolmenu", -> State.showExtraTools = not State.showExtraTools
  Events.addHandler "game:genchanged", (e) -> State.squaresToGenerate = parseInt(e.value, 10)
  Events.addHandler "game:clearstorage", ->
    window.localStorage.clear()
    Theme.load()
    Events.emit type: "game:clear"
    History.clear()
  Events.addHandler "game:theme", -> Theme.next()

renderSquare = (val, index) ->
  classes = ".square"
  if index is State.selected then classes += ".sel"
  if index in State.lockedSquares then classes += ".locked"
  h ".square-border", { onclick: -> Events.emit type: "game:square", value: index },
    h(classes,
      if val.length is 1 then val else h(".mininum", if i in val then i else " ") for i in "123456789")

renderNum = (n) ->
  leftev = type: "game:num", value: n, historical: true
  rightev = _.merge all: true, leftev
  doubleButton n, leftev, rightev, n, ".num"

extraToolMenu = ->
  filled = (x for x in State.board when x.length == 1).length
  guessed = (x for x in State.board when x.length > 1).length
  empty = 81 - (filled + guessed)
  h ".menu", [
    h ".info.two", [
      h "div", "#{History.length()} history entries"
      h "div", h("span.clickable", { onclick: -> Events.emit type: "game:clearstorage" }, "clear local storage")]
    h ".info", [
      h "div", "copy url to save puzzles"
      h "div", "hover over buttons for help"
      h "div", h("span.clickable", { title: "switch between system, light and dark", onclick: -> Events.emit type: "game:theme" }, "theme: #{Theme.current()}")]
    h ".info", [
      h "div", "filled #{filled} / guessed #{guessed} / empty #{empty}"
      h "div", [
        "generate "
        h "input.micro",
          type: "number",
          min: 25,
          max: 75
          value: State.squaresToGenerate,
          onchange: (e) -> Events.emit type: "game:genchanged", value: e.target.value
        " squares"]
      h "div", h("span.clickable", { title: "empty the whole board (can be undone)", onclick: -> Events.emit type: "game:clear", historical: true }, "clear board")]]

infoText = ->
  toolText = "#{if State.showExtraTools then "hide" else "show"} advanced tools"
  [h "a", { href: "https://github.com/sigurdo/smudoku" }, "s\u03BCdoku v1.0.1"
   h "div", ["elapsed ", h("span#game-timer", "00:00")]
   h "div", h("span.clickable", { onclick: -> Events.emit type: "game:toolmenu" }, toolText)]

# Helper that creates a button which emits one event when left-clicked,
# and a different event when right-clicked. Long-pressing the button
# also emits the right-click event (for mobile clients).
doubleButton = (text, leftev, rightev, title, classes) ->
  if typeof leftev is "string" then leftev = type: leftev
  if typeof rightev is "string" then rightev = type: rightev
  timeout = null
  rightfn = ->
    timeout = null
    Events.emit rightev
  attributes =
    title: title ? ""
    onmouseup: ->
      if timeout isnt null
        clearTimeout(timeout)
        Events.emit leftev
      e.preventDefault()
    onmousedown: (e) ->
      if e.button is 2
        rightfn()
      if e.button is 0
        timeout = window.setTimeout rightfn, 1000
      e.preventDefault()
    oncontextmenu: (e) -> e.preventDefault()
  h("button" + (classes ? ""), attributes, text)

module.exports =
  registerEvents: registerEvents
  render: () ->
    h 'div#app', [
      h ".menu", [
        doubleButton "", "game:undo", "game:undoAll", "undo / reset", ".icon-undo"
        doubleButton "", "game:redo", "game:redoAll", "redo / redo-all", ".icon-redo"
        h ".info", infoText()
        doubleButton "", { type: "game:new", historical: true }, { type: "game:clear", historical: true }, "new / clear", ".icon-clear"
        doubleButton "", "game:hint", { type: "game:solve", historical: true }, "hint / solve", ".icon-solve"]
      extraToolMenu() if State.showExtraTools
      h ".sudoku-board",
        renderSquare(val, i) for val, i in State.board
      h ".sudoku-nums",
        renderNum(n) for n in "123456789"]