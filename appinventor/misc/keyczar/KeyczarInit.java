// -*- mode: java; c-basic-offset: 2; -*-
package keyczar;

import java.io.File;
import org.keyczar.KeyczarTool;

/** Generates a Keyczar crypt keystore: create, addkey, promote version 1. */
public final class KeyczarInit {
  private KeyczarInit() {}

  public static void main(String[] args) {
    if (args.length != 1) {
      throw new IllegalArgumentException("Usage: KeyczarInit <keystore-dir>");
    }
    File dir = new File(args[0]);
    if (!dir.exists() && !dir.mkdirs()) {
      throw new IllegalStateException("Could not create " + dir);
    }
    String location = dir.getPath();
    KeyczarTool.main(new String[] {"create", "--purpose=crypt", "--location=" + location});
    KeyczarTool.main(new String[] {"addkey", "--location=" + location});
    KeyczarTool.main(new String[] {"promote", "--version=1", "--location=" + location});

    File meta = new File(dir, "meta");
    File key = new File(dir, "1");
    if (!meta.isFile() || !key.isFile()) {
      throw new IllegalStateException("Keyczar output missing in " + dir);
    }
  }
}
