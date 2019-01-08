using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetIOUTran_Base_RptAustRt : BaseRt {

        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public string pIsEnablePrintContractNo { get; set; }
    }
}
