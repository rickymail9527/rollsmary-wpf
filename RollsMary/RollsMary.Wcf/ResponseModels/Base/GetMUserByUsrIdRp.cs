using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetMUserByUsrIdRp : BaseRp {
        [DataMember]
        public List<GetMUserByUsrIdResult> m_lst { get; set; }
    }
}