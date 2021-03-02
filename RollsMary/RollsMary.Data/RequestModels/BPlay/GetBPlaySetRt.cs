using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetBPlaySetRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pYearMth { get; set; }
    }
}