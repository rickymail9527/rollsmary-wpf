using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCagegoryOptLst {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static AgentCagegoryOptLst() {
            _list.Add(new Option() { Key = "COMP_ACC", Title = Lang.txtAgentCagegoryTypeCompAcc });
            _list.Add(new Option() { Key = "RESERVED_ACC_NO", Title = Lang.txtAgentCagegoryTypeReservedAcc });
            _list.Add(new Option() { Key = "OTHER_LINEGRP_ACC", Title = Lang.txtAgentCagegoryTypeOtherLineGrpAcc });
            _list.Add(new Option() { Key = "SPECIAL_CASH_ACC", Title = Lang.txtAgentCagegoryTypeSpecialCashAgent });
            _list.Add(new Option() { Key = "SPECIAL_M_ACC", Title = Lang.txtAgentCagegoryTypeSpecialMAgent });
            //R#43700 OP#16359 [好e投]1.設定好E投 [特批M戶口] R#43700 OP#16359 [好e投]1.設定好E投 [特批M戶口]
            _list.Add(new Option() { Key = "SPECAPP_M_ACC", Title = Lang.txtAgentCagegoryTypeSpecialMCashSalary });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (_list.Count > 0 && _listAll.Count == 0) {
                    _listAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
                    _listAll.AddRange(_list);
                }
                return _listAll;
            }
        }
    }
}