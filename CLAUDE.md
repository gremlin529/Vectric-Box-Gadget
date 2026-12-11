any ux generated for this project or changes to html files needs to be compatible with internet exploer 7 host

Name Lua test files with the `.xlua` extension, not `.lua`: VCarve discovers `.lua` files as gadgets.

Dovetail boxes: Front and Back are cut from their outside face, so the face the toolpaths cut ends up on the OUTSIDE of the box (the Assembled sheet handling places them flipped). On a dovetail box, never give Front or Back an inward-facing detail cut from the top: no grooves (sliding bottom/lid, dividers), no blind connectors (sockets that don't go through, e.g. Blind fingers), no other pocket or recess meant to face inside. Through cuts are fine. The same applies to a Fingers bottom or lid on a dovetail box: it is turned over to fit the walls' angled tails, so its cut face is on the outside too. Left and Right (and a Flat / Inset / Grooved bottom or lid) are cut from the inside face and can carry such details. See the header of `Assembly.xlua` for how existing features handle this (`DividerAlongFloats`, the "Front Groove (flipped)" sheet).

IE7 zoom quirk (the dialog zooms with `document.body.style.zoom`): in VCarve's IE7 host, the zoom is NOT applied to
- anything with `position: absolute`, and
- anything put into the isometric view (`#BoxIsoView`) through innerHTML after the page has loaded - even plain normal-flow content.

Such content stays at 100% and lands small and in the wrong place when zoomed. So: build new dialog UI with floats / normal flow, and size anything that goes into `#BoxIsoView` (shapes, labels, messages) by hand with `isoZoomFix(view)` - width, height, line-height, font-size and positions all multiplied by it, the way the labels and the "Your box is being drawn" message do. Headless Edge / other browsers zoom everything correctly, so this can't be caught in a screenshot there; check every new piece of UI for it explicitly.
