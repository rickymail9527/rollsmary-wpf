using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetUoXRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDnAgentCodeIn { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMth { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public short? pBonusPtType { get; set; }

        [DataMember]
        public int? pDrinkGroup { get; set; }

        [DataMember]
        public string pSearchKey { get; set; }

        [DataMember]
        public string pOrderKey { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int? pLastMonth { get; set; }
    }
}