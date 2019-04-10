using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleTranPaidRt : BaseRt {

        [DataMember]
        public List<GetSettleTranMgmDtlResult> pSettleTranMgmDtlLst { get; set; }

        [DataMember]
        public char pTryRun { get; set; }

        [DataMember]
        public char pIsTransfer { get; set; }

        [DataMember]
        public string pSettleTranGuid { get; set; }

        [DataMember]
        public string pStoreCard { get; set; }

        [DataMember]
        public string pSettleMth { get; set; }

        [DataMember]
        public string pDepositor { get; set; }

        [DataMember]
        public long pCustomerRid { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public long pCentralUpdBy { get; set; }

        [DataMember]
        public string pIVRAuthBy { get; set; }

        [DataMember]
        public DateTime pIVRAuthDt { get; set; }

        [DataMember]
        public string pIsSettleCurExp { get; set; }

        [DataMember]
        public string pGUID { get; set; }
    }
}