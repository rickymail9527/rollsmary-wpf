using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetRoveListResult {

        [DataMember]
        public string wSourceOfFundExt {
            get {
                string _result = wSourceOfFund;
                foreach (Option opt in SourceOfFundOptionLst.Options.OrderByDescending(x => x.Key.Length))
                    _result = _result.Replace(opt.Key, opt.Title);
                return string.IsNullOrEmpty(_result) ? wOtherSourceOfFund : _result;
            }
            set { }
        }


    }
}
