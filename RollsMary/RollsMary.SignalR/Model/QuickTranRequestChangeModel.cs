using System;

namespace RollsMary.SignalR.Model {
    public class QuickTranRequestChangeModel {
        public long RowID { get; set; }
        
        public string wAction { get; set; }
        
        public string wAgentCode { get; set; }
        
        public int wCompNo { get; set; }
        
        public string wCustName { get; set; }
        
        public long wCustWinLossTranRID { get; set; }
        
        public string wFromDeviceUID { get; set; }
        
        public long wFromFollowBy { get; set; }
        
        public int wFromSeatID { get; set; }
        
        public string wFromStaffName { get; set; }
        
        public string wFromTableCodeIn { get; set; }
        
        public string wFromTableName { get; set; }
        
        public string wSeatType { get; set; }
        
        public string wToDeviceUID { get; set; }
        
        public long wToFollowBy { get; set; }
        
        public int wToSeatID { get; set; }
        
        public string wToStaffName { get; set; }
        
        public string wToTableCodeIn { get; set; }
        
        public string wToTableName { get; set; }
        
        public long wUpdBy { get; set; }
    }
}
