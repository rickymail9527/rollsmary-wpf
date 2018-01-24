using RollsMary.Data.DataContext.AccountingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {

    [DataContract]
    public class GlVouCUDRt : BaseRt {
        [DataMember]
        public List<GetGlVou_ByRowIDResult> pGlVouLstData { get; set; }

        [DataMember]
        public List<GetVouDtlResult> pGlVouDtlLstData { get; set; }

        [DataMember]
        public List<GetGlVouImageListResult> pGlVouImageListData { get; set; }

        [DataMember]
        public string pSessionInfo { get; set; }
    }
}
