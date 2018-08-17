using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetRollTranInForPlaceByCageRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        //[DataMember]
        //public string pPlaceExcludeLineGrp { get; set; }
        [DataMember]
        public string pShowOffline { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> pDate { get; set; }

        [DataMember]
        public long? pRowID { get; set; }
    }
}