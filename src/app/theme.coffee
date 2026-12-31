###
  theme - lets the user override the system's light/dark theme.
  The choice is kept in its own localStorage entry instead of in State, because State ends up in the URL,
  and opening a puzzle somebody shared should not change your theme.
###

themes  = ["system", "light", "dark"]
current = "system"

apply = -> document.documentElement.setAttribute "data-theme", current

module.exports =
  current: -> current
  load: ->
    stored = window.localStorage.getItem "theme"
    current = if stored in themes then stored else "system"
    apply()
  next: ->
    current = themes[(themes.indexOf(current) + 1) % themes.length]
    window.localStorage.setItem "theme", current
    apply()
