using System;
namespace RollsMary.Share.Models {
    public class WsOperateTranCompModel {
        public Int64 wOperateTranRID { get; set; }

        public Int64 wOperateCompRID { get; set; }

        public decimal wRatio { get; set; }

        public string wCompGroup { get; set; }

        public bool wFromApp { get; set; }

        public WsOperateTranCompModel() {
            this.wOperateCompRID = 0;
            this.wOperateTranRID = 0;
            this.wRatio = 0;
            this.wCompGroup = "";
            this.wFromApp = false;
        }
    }
}
