package com.google.appinventor.components.runtime.ext;

import com.google.appinventor.components.annotations.DesignerComponent;
import com.google.appinventor.components.annotations.SimpleObject;
import com.google.appinventor.components.common.ComponentCategory;
import com.google.appinventor.components.runtime.AndroidNonvisibleComponent;
import com.google.appinventor.components.runtime.Form;

@DesignerComponent(
    version = 1,
    category = ComponentCategory.EXTENSION,
    nonVisible = true,
    description = "Bazel packaging probe extension")
@SimpleObject(external = true)
public class PackExt extends AndroidNonvisibleComponent {
  public PackExt(Form form) {
    super(form);
  }
}
