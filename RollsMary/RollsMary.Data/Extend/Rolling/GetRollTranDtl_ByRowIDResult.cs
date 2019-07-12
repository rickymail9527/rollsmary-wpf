using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.RollingContext {
    public partial class GetRollTranDtl_ByRowIDResult {
        private string _wOperateTranDtlXML;

        [DataMember]
        public string wOperateTranDtlXML
        {
            get
            {
                return _wOperateTranDtlXML;
            }
            set { _wOperateTranDtlXML = value; }
        }
    }
}
