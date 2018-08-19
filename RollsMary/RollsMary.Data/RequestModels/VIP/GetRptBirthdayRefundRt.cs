using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public sealed class GetRptBirthdayRefundRt : BaseRt {
        [DataMember]
        public string pXMLFilter { get; set; }

    }
}
