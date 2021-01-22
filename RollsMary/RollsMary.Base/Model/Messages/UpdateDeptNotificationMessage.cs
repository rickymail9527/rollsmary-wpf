using GalaSoft.MvvmLight.Messaging;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Base.Model {
    public class UpdateDeptNotificationMessage : MessageBase {
        public long pRowID { get; set; }
    }
}
