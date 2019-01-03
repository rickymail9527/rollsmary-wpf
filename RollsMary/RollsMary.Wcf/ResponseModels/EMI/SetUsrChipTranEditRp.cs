using RollsMary.Data.DataContext.EMIDataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.EMI {
    [DataContract]
    public class SetUsrChipTranEditRp : BaseListRp {
        [DataMember]
        public List<SetUsrChipTranEditResult> wLst { get; set; }
    }
}