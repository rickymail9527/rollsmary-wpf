using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.Constants
{
    public enum CreditApplicationStatus
    {
        UNKNOWN,
        PENDING = 'P',
        APPROVED = 'A',
        REJECTED = 'R',
        CANCELLED = 'C'
    }
}
