using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignTourDtlRt : BaseListRt {

        [DataMember]
        public List<GetForeignTourDtlByRIDResult> pData { get; set; }
    }
}