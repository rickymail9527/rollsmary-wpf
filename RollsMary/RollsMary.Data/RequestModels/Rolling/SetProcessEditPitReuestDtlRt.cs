using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.Rolling_SUNERPContext;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetProcessEditPitReuestDtlRt : BaseListRt {

        [DataMember]
        public List<GetPitRequestListResult> wLst { get; set; }


        [DataMember]
        public long UpdBy { get; set; }


    }
}
