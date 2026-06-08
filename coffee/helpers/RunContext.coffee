global.RunContext = bow
  methods:
    createScript: (code) ->
      @script = await @session.createScript Script { code }
      @script
    run: (fn) ->
      fn ?= @fn
      fn.call @
  init:
    path: -> if @startsWith '/' then @ else "#{process.cwd()}/#{@}"
    fn: null
  setup: ->
    @device = await frida.getLocalDevice()
    @pid = await @device.spawn [@path]
    AtExit => process.kill @pid

    p """
      Spawned target process with
        path: #{@path}
        pid: #{@pid}
    """
    p()

    @session = await @device.attach @pid
    @
