using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRptTaskSheetRp : BaseRp {
        [DataMember]
        public byte[] pData { get; set; }
    }
}