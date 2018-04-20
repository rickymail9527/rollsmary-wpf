using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollTranForUpdateByCageRt : BaseListRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        #region Filter in RollTranMgmLst

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCardCode { get; set; }

        [DataMember]
        public DateTime? pInDateTimeFrom { get; set; }

        [DataMember]
        public DateTime? pInDateTimeTo { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pChipType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        #endregion Filter in RollTranMgmLst
    }
}