using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetPokerCompanyLstRp : BaseListRp {

        [DataMember]
        public List<GetPokerCompanyLstResult> wLst { get; set; }
    }
}