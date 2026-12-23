package com.google.appinventor.client;

import java.io.File;
import org.junit.runner.JUnitCore;
import org.junit.runner.Result;
import org.junit.runner.notification.Failure;

/**
 * Sets GWT prod args from TEST_TMPDIR, then runs OdeTest.
 * Bazel does not expand $TEST_TMPDIR inside jvm_flags.
 */
public final class OdeTestMain {
  private OdeTestMain() {}

  public static void main(String[] args) {
    String tmp = System.getenv("TEST_TMPDIR");
    if (tmp == null || tmp.isEmpty()) {
      tmp = System.getProperty("java.io.tmpdir");
    }
    File gen = new File(tmp, "gen");
    File war = new File(tmp, "war");
    gen.mkdirs();
    war.mkdirs();
    // Match Ant AiClientLibTests aij-prod=true: -prod, not -devMode.
    System.setProperty(
        "gwt.args",
        "-prod -gen " + gen.getAbsolutePath() + " -war " + war.getAbsolutePath());

    Result result = JUnitCore.runClasses(OdeTest.class);
    for (Failure failure : result.getFailures()) {
      System.err.println(failure.toString());
      if (failure.getException() != null) {
        failure.getException().printStackTrace();
      }
    }
    System.out.println(
        "OdeTest: " + result.getRunCount() + " run, " + result.getFailureCount() + " failed");
    System.exit(result.wasSuccessful() ? 0 : 1);
  }
}
