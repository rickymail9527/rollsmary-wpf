using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetPrintoutAlignLstRt : BaseRt {

        [DataMember]
        public long wRowID { get; set; }

        [DataMember]
        public string wCompGroupID { get; set; }

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wCageCodeIn { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }

        [DataMember]
        public string wTableName { get; set; }
    }
}