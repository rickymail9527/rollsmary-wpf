using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class GetOperateTranDtlByRefNoOutsideBySeqNoRt : BaseRt {
        [DataMember]
        public string pRefNoOutside { get; set; }

        [DataMember]
        public int pSeqNo { get; set; }

        [DataMember]
        public bool pIsCentralRequest { get; set; }
    }
}
