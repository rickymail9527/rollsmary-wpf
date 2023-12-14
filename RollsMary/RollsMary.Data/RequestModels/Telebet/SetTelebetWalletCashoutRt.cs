using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetWalletCashoutRt : BaseRt {
        [DataMember]
        public List<GetTelebetWalletTranByRowIDResult> pData { get; set; }

        [DataMember]
        public List<GetMarkerListForOrderingResult> pData2 { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public char? pTryRun { get; set; }
    }
}
