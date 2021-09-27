using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetExcelExportRp : BaseRp {

        [DataMember]
        public byte[] pData { get; set; }
    }
}