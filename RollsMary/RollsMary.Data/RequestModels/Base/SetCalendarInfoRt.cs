using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetCalendarInfoRt : BaseListRt {

        [DataMember]
        public List<GetCalendarInfoResult> pLst { get; set; }

        [DataMember]
        public int pTestMode { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }

        [DataMember]
        public char? pReturnResultSet { get; set; }
    }
}