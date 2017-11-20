using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.EMI {
    [DataContract]
    public class SetUsrCapitalRt : BaseRt {
        [DataMember]
        public TransferModel pTransferModel { get; set; }

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public char pTryRun { get; set; }

        [DataMember]
        public long pRequestRid { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pSysRemark { get; set; }

        [DataMember]
        public bool pIsPrint { get; set; }
    }
}
