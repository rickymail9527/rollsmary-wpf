using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetActiveRptRp : BaseRp {

        [DataMember]
        public byte[] pData { get; set; }
    }
}