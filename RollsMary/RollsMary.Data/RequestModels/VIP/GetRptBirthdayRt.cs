using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public sealed class GetRptBirthdayRt : BaseRt {
        [DataMember]
        public string pXMLFilter { get; set; }

        [DataMember]
        public string pContactWay { get; set; }

    }
}
