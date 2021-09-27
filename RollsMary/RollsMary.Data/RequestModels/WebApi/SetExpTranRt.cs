using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetExpTranRt : BaseRt {

        [DataMember]
        public List<GetExpTranByRowId_ForCRMResult> pData { get; set; }
    }
}