using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.Rolling_SUNERPContext {
    public partial class GetPitRequestListResult {

        private bool _wIsSelected;
        [DataMember]
        public bool wIsSelected
        {
            get
            {

                return _wIsSelected;
            }
            set
            {
                _wIsSelected = value;
            }
        }

        private bool _IsShowRequestDtl;
        [DataMember]
        public bool IsShowRequestDtl
        {
            get
            {

                return _IsShowRequestDtl;
            }
            set
            {
                _IsShowRequestDtl = value;
            }
        }
    }
}
