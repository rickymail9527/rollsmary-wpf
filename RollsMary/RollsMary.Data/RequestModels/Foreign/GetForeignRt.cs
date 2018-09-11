using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class GetForeignRt : BaseRt {

        [DataMember]
        public string pForeignTourNo { get; set; }

        [DataMember]
        public long pForeignTranRID { get; set; }

        [DataMember]
        public long pForeignTranDtlRID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}