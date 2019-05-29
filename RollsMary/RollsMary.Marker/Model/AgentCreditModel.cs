using System;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Marker.Model {
    public class AgentCreditModel {
        public AgentCreditModel() {
            wURemark = string.Empty;
            wColor = string.Empty;
            PopUpType = AgentCreditPopUpType.NONE;
        }

        public String wDesc { get; set; }
        public decimal wCreditAmt { get; set; }
        public decimal wOsIOUAmt { get; set; }
        public decimal wCreditRemain { get; set; }
        public string wURemark { get; set; }
        public string wColor { get; set; }
        public AgentCreditPopUpType PopUpType { get; set; }

        public bool IsEnable {
            get { return PopUpType != AgentCreditPopUpType.NONE; }
        }
    }


}
