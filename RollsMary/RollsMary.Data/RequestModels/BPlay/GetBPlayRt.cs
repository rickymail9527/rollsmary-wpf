using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetBPlayRt : BaseRt {

        [DataMember]
        public string pBPlayRefNo { get; set; }

        [DataMember]
        public long pBPlayTranRID { get; set; }

        [DataMember]
        public long pBPlayTranDtlRID { get; set; }
    }
}