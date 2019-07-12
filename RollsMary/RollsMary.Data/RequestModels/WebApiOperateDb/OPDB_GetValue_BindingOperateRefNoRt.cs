using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_BindingOperateRefNoRt : BaseRt {
        [DataMember]
        public string pRefNoOperate { get; set; }
    }
}
