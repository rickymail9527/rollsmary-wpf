using RollsMary.Data.DataContext.EMIDataContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.EMI {
    [DataContract]
    public class SetUsrChipTranEditRt : BaseRt {
        [DataMember]
        public TransferModel pTransferModel { get; set; }
        [DataMember]
        public long pUsrChipTranRid { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public char pTryRun { get; set; }
    }
}
