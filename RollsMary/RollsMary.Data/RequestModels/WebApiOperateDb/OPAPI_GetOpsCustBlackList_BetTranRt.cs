using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {

    [DataContract]
    public class OPAPI_GetOpsCustBlackList_BetTranRt : BaseListRt {

        [DataMember]
        public List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranModel> pLst { get; set; }




    }
}