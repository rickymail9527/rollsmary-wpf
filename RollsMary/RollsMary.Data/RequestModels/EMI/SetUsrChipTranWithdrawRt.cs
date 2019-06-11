using RollsMary.Data.DataContext.EMIDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.EMI {

    [DataContract]
    public class SetUsrChipTranWithdrawRt : BaseRt {
        [DataMember]
        public List<GetUsrChipTranResult> pData { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
        [DataMember]
        public long pAuthBy { get; set; }
        [DataMember]
        public char pTryRun { get; set; }

        [DataMember]
        public bool pIsPrint { get; set; }// used for print save
    }
}
