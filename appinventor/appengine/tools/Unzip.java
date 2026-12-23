// -*- mode: java; c-basic-offset: 2; -*-
package tools;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.zip.ZipEntry;
import java.util.zip.ZipFile;

/** Extracts named zip/jar entries into a destination directory. */
public final class Unzip {
  private Unzip() {}

  public static void main(String[] args) throws Exception {
    if (args.length < 3) {
      throw new IllegalArgumentException("Usage: Unzip <zip> <destdir> <entry>...");
    }
    File destDir = new File(args[1]);
    if (!destDir.exists() && !destDir.mkdirs()) {
      throw new IllegalStateException("Could not create " + destDir);
    }
    try (ZipFile zip = new ZipFile(args[0])) {
      for (int i = 2; i < args.length; i++) {
        String name = args[i];
        ZipEntry entry = zip.getEntry(name);
        if (entry == null) {
          throw new IllegalStateException("Missing zip entry: " + name);
        }
        File out = new File(destDir, new File(name).getName());
        File parent = out.getParentFile();
        if (parent != null && !parent.exists() && !parent.mkdirs()) {
          throw new IllegalStateException("Could not create " + parent);
        }
        try (InputStream in = zip.getInputStream(entry);
            FileOutputStream fos = new FileOutputStream(out)) {
          in.transferTo(fos);
        }
      }
    }
  }
}
