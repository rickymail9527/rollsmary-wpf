using System;

namespace RollsMary.SignalR.Model {

    public class PushDataChangeModel {
        public long RowID { get; set; }
        public string wTarget { get; set; }
        public string wValue { get; set; }
        public string wType { get; set; }
        public DateTime wUpdDt { get; set; }
    }
}