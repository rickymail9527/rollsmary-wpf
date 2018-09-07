using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetFunctionFilterRt : BaseRt {

        [DataMember]
        public List<GetFunctionFilterResult> pLst { get; set; }
    }
}