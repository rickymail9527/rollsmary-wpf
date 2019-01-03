using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Core {
    public class SetDeptNotificationRt : BaseRt{
        public List<SetDeptNotificationResult> pData { get; set; }
    }
}
