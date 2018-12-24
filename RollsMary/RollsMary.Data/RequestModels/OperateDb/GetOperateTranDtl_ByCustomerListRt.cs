using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtl_ByCustomerListRt : BaseListRt {
        [DataMember]
        public List<Share.Models.OpKeyModel> pCustomerList { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pNickName { get; set; }
    }
}
