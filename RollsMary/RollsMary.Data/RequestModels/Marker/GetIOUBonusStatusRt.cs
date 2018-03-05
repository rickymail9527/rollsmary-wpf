using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUBonusStatusRt : BaseRt {

        [DataMember]
        public string pRefNo { get; set; }
    }
}