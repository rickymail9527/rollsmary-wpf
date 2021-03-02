using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetIOUTran_RptAustRt : BaseRt {

        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public string pIsEnablePrintContractNo { get; set; }
    }
}
