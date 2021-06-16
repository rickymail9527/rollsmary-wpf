using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class SetTransferSMSCentreRt : BaseSMSRt {

        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCageCName { get; set; }

        [DataMember]
        public string pCageEName { get; set; }

        [DataMember]
        public string pExcludeAgent { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public bool pSendUpAgent { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public bool pPreviewMode { get; set; }

        [DataMember]
        public bool pNotSendMode { get; set; }

        [DataMember]
        public List<string> pTranType { get; set; }

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pIsVoid { get; set; }
        [DataMember]
        public long pTelebetWalletRowID { get; set; }

        [DataMember]
        public string pFlowCd { get; set; }
    }
}