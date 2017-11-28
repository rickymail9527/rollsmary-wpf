using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetExcelReportRp : BaseRp {

        [DataMember]
        public byte[] pData { get; set; }
    }
}