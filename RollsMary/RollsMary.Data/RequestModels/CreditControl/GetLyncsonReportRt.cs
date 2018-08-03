using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetLyncsonReportRt : BaseRt {

        [DataMember]
        public long? pRowID { get; set; }

    }
}