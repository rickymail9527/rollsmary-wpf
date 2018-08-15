using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetRollTranInForPlaceByCageV2Rt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pPlaceExcludeLineGrp { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pShowOffline { get; set; }

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pCustomerName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pSMSStatus { get; set; }

        [DataMember]
        public string pSizeType { get; set; }



    }
}
