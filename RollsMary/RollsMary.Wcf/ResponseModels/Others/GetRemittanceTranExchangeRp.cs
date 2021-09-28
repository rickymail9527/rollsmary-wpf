using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Share.Models.SUNERP_EX;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetRemittanceTranExchangeRp : BaseListRp {
        [DataMember]
        public List<GetRemittanceTranExchangeModel> wLst { get; set; }
    }
}