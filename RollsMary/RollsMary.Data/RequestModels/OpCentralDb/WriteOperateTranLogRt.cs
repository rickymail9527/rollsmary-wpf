using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class WriteOperateTranLogRt : BaseRt {
        [DataMember]
        public string pOperation { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pRefNoOutside { get; set; }

        [DataMember]
        public string pDataObj { get; set; }

        [DataMember]
        public string pIsError { get; set; }

        [DataMember]
        public string pErrorMsg { get; set; }
    }
}
