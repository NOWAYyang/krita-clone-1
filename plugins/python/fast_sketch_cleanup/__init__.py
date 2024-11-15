from .fast_sketch_cleanup import FastSketchCleanup

# And add the extension to Krita's list of extensions:
app = Krita.instance()
# Instantiate your class:
extension = FastSketchCleanup(parent = app)
app.addExtension(extension)
