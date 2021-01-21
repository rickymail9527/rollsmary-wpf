using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.Rolling_SUNERPContext;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetProcessEditPitReuestDtlRp : BaseListRp {

        [DataMember]
        public List<SetProcessEditPitReuestDtlResult> wLst { get; set; }


    }
}
