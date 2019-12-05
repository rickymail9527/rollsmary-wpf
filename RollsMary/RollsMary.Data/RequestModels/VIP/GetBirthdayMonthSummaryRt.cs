using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public sealed class GetBirthdayMonthSummaryRt : BaseRt {
        [DataMember]
        public string pXMLFilter { get; set; }
    }
}
