namespace AcsFabric.Data {

    public enum QueryOpEnum {
        Equal = 0,
        Like = 1,
        GreaterThan = 2,
        LessThan = 3,
        Between = 4
    }

    public enum RecordState {
        New = 0,
        Edit = 1,
        Delete = 3,
        Unknown = -1
    }

    public static class CONST {

        public static class RecordState {
            public static string ADDED = "added";
            public static string MODIFIED = "modified";
            public static string DELETED = "deleted";
            public static string DETACHED = "detached";
            public static string UNCHANGED = "unchanged";
        }
    }
}