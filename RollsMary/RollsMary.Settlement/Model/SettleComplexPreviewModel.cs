using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using System.Collections.Generic;
using RollsMary.Settlement.SettlementService;
using System;

namespace RollsMary.Settlement.Model {
    public class SettleComplexPreviewModel : ModelBase {
        public List<GetSettleTranMgmDtlResult> SettleTranMgmLst { get; set; }
        // SettleTranPaid
        public string Remark { get; set; }

        public string LineGrp { get; set; }

        public string Guid { get; set; }

        public char TryRun { get; set; }

        public string StoreCard { get; set; }

        public string SettleMth { get; set; }

        public string Depositor { get; set; }

        public long? CustomerRid { get;set;}

        public long? CentralUpdBy { get; set; }

        public string TransferGuid { get; set; }

        // RollBack
        public string Type { get; set; }

        public string RollBackGUID { get; set; }
        public string IsSettleCurExp { get; set; }       
   
    }
}
