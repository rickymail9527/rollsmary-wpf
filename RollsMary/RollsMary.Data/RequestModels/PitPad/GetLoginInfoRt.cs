using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetLoginInfoRt : BaseRt {

        [DataMember]
        public int? wCompMainNo { get; set; }

        [DataMember]
        public string wCageMainCodeIn { get; set; }

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wCageCodeIn { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }

        [DataMember]
        public DateTime? wAdj_Date { get; set; }

        [DataMember]
        public string wAdj_Shift { get; set; }

        [DataMember]
        public long? wUsrRid { get; set; }
    }
}