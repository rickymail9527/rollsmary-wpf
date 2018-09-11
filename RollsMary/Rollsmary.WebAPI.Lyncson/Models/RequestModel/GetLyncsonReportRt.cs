using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.Lyncson.RequestModels {

    [DataContract]
    public class GetLyncsonReportRt : BaseRt {

        [DataMember]
        public long? pRowID { get; set; }

    }
}