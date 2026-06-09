require './helpers'

Run 'bin/hello',
  script: '''
    Process.attachThreadObserver
      onAdded: (thread) ->
        o thread
  '''
