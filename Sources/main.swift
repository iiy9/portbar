let model = Model()
MenuApp(symbol: "network", onOpen: model.open, onClose: model.close, panel: Panel(model: model)).run()
