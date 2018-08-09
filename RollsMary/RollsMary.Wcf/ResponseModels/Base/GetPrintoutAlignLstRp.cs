using RollsMary.Data.RequestModels.Base;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetPrintoutAlignLstRp : BaseRp {
        [DataMember]
        public List<PrintoutAlignTypesRt> m_lst { get; set; }
    }
}