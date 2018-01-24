using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class WriteErrorLogRt : BaseRt {
        [DataMember]
        public int pMainCompNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLogCode { get; set; }

        [DataMember]
        public string pLogInfo { get; set; }
    }
}
