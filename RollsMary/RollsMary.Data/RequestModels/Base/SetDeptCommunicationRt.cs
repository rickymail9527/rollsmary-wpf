using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Base {
    public class SetDeptCommunicationRt : BaseRt {
        public List<SetDeptCommunicationResult> pData { get; set; }
    }
}
