using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    /// <summary>
    /// Insert/Update貸款管理
    ///
    /// </summary>
    [DataContract]
    public class SetIOUTranRt : BaseRt {

        [DataMember]
        public List<GetIOUTran_ByRowIDResult> pIOUTranData { get; set; }
    }
}