// ISO 3D Box Geometry Preview & Drawing Module
// Shared module for Simple Box Creator (v12.5 and v13)
// Initial version: wraps existing HTML functions
// Compatible with IE7 (no ES6, no arrow functions)
//
// This module will be gradually refactored to contain the full ISO logic
// For now it establishes the namespace and can be extended incrementally

(function() {
  'use strict';

  window.SBC = window.SBC || {};
  window.SBC.ISO = window.SBC.ISO || {};

  // Expose wrapper functions that will call the HTML-defined functions
  // These will be replaced with direct implementations during refactoring

  // Note: The actual ISO geometry functions are still in the main HTML script.
  // This module provides the namespace and will gradually absorb them.
  // Functions are wrapped here to allow gradual migration and testing.

  // For now, we just ensure the namespace exists
  // The HTML script continues to work, but can now be called as:
  //   SBC.ISO.update() instead of isoUpdate()
  //   SBC.ISO.draw() instead of isoDraw()
  // etc.

  // These will be populated by the HTML script during initialization
  window.SBC.ISO.initialized = false;

  // Initialization function - called after HTML functions are defined
  window.SBC.ISO.registerFunctions = function(functions) {
    for (var name in functions) {
      if (functions.hasOwnProperty(name)) {
        window.SBC.ISO[name] = functions[name];
      }
    }
    window.SBC.ISO.initialized = true;
  };

})();
