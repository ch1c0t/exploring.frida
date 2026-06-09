require './helpers'

Run 'bin/hello',
  script: '''
    Process.attachModuleObserver
      onAdded: (m) ->
        o m
  '''
