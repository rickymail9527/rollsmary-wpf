using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.EMI.Models {
     
    // 1.1 Get Available Bal
    public class EMI_GetAvailabelBal : WsMsg {
        public int wMsgNo { get; set; }

        public string wCardNo { get; set; }
        public decimal wCapitalBal { get; set; }
        public decimal wChipBal { get; set; }
        public EMI_GetAvailabelBal() {
            this.Reset();
        }

        public override void Reset() {
         
            base.Reset();
        }
        
    }


    // 1.2 Perform Expense
    public class EMI_SetUsrChipTranWithdraw : WsMsg {
        public int wMsgNo { get; set; }

        public long wAcsId { get; set; }
        public EMI_SetUsrChipTranWithdraw() {
            this.Reset();
        }

        public override void Reset() {

            base.Reset();
        }

    }

    // 1.3 Reverse Expense
    public class EMI_SetUsrChipRollBack : WsMsg {
        public int wMsgNo { get; set; }

        public long wAcsId { get; set; }
        public EMI_SetUsrChipRollBack() {
            this.Reset();
        }

        public override void Reset() {

            base.Reset();
        }

    }

}