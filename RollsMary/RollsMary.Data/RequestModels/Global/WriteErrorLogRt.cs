using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class WriteErrorLogRt : BaseRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pLogCode { get; set; }

        [DataMember]
        public string pLogInfo { get; set; }

        [DataMember]
        public string pParam { get; set; }

        //[DataMember]
        //public string pType { get; set; }
    }
}