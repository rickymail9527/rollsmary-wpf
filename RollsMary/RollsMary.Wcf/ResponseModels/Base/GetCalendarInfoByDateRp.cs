using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetCalendarInfoByDateRp : BaseListRp {

        [DataMember]
        public List<GetCalendarInfoByDateResult> wLst { get; set; }
    }
}