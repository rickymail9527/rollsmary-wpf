using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetPropsChipTranRp : BaseListRp {
        [DataMember]
        public List<GetPropsChipTranResult> wLst { get; set; }
    }
}