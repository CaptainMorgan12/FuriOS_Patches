/* Android asks every app which orientation it wants. An app that only allows portrait gets a narrow strip in
 * landscape. Map these requests to "any", so that it fills the display. Android keeps this in memory only.
 * CLASSPATH=<this file> app_process / Fill on|off     needs MANAGE_ACTIVITY_TASKS, which the shell user has */
public class Fill {
  static Object call(Object o, String name) throws Exception { return o.getClass().getMethod(name).invoke(o); }
  public static void main(String[] args) throws Exception {
    boolean on = args.length > 0 && args[0].equals("on");
    int[] from = { 1, 5, 7, 9, 12 };        // portrait, nosensor, sensorPortrait, reversePortrait, userPortrait
    int[] to = { -1, -1, -1, -1, -1 };      // unspecified
    Object tasks = Class.forName("android.app.ActivityTaskManager").getMethod("getService").invoke(null);
    Object organizer = call(call(tasks, "getWindowOrganizerController"), "getTaskOrganizerController");
    organizer.getClass().getMethod("setOrientationRequestPolicy", boolean.class, int[].class, int[].class)
        .invoke(organizer, on, on ? from : null, on ? to : null);
    System.out.println("portrait-only apps fill the display in landscape: " + (on ? "on" : "off"));
  }
}
