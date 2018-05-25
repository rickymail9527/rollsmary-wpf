using System;

namespace CRM.Share.Helper {
    public static class PathUtils {
        public static string CurrentPath() {
            return Environment.CurrentDirectory.Replace("StartUpRollsClient", "").TrimEnd('/', '\\');
        }
    }
}
