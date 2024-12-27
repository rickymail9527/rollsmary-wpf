using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Wcf.ExtendProcess {
    public interface ISlowdownProcess {
        Task ProcessAsync(string requestURI="");
    }
}
