namespace RollsMary.SignalR.Model {
    public class VersionChangeModel {
        public long RowID { get; set; }
        public string wVersion { get; set; }
        public char wForceUpdate { get; set; }
        public string wType { get; set; }
    }
}
