using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetHotel_ReportRt : BaseListRt {

        [DataMember]
        public char pStatus { get; set; }
    }
}