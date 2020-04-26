using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetCalendarInfoListRp : BaseListRp {

        [DataMember]
        public List<GetCalendarInfoListResult> wLst { get; set; }
    }
}