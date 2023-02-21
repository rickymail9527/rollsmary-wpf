using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetPrintoutAlignRt : BaseRt {

        [DataMember]
        public List<PrintoutAlignTypesRt> m_lst;
    }
}