using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateTranSectionTempResult {

        [DataMember]
        public List<long> wCompChgLst { get; set; }

    }
}
