using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentAccountTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentAccountTypeLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.global_txtAgentAccountType1 });
            __lst.Add(new Option() { Key = "2", Title = Lang.global_txtAgentAccountType2 });
            __lst.Add(new Option() { Key = "3", Title = Lang.global_txtAgentAccountType3 });
            __lst.Add(new Option() { Key = "4", Title = Lang.global_txtAgentAccountType4 });
            __lst.Add(new Option() { Key = "5", Title = Lang.global_txtAgentAccountType5 });
            __lst.Add(new Option() { Key = "6", Title = Lang.global_txtAgentAccountType6 });
            __lst.Add(new Option() { Key = "7", Title = Lang.global_txtAgentAccountType7 });
        }

        public static List<Option> Options { get { return __lst; } }


        /*

          <data name="global_txtAgentAccountType1" xml:space="preserve">
            <value>太陽客戶</value>
          </data>
          <data name="global_txtAgentAccountType2" xml:space="preserve">
            <value>金太陽</value>
          </data>
          <data name="global_txtAgentAccountType3" xml:space="preserve">
            <value>卓越</value>
          </data>
          <data name="global_txtAgentAccountType4" xml:space="preserve">
            <value>非凡</value>
          </data>
          <data name="global_txtAgentAccountType5" xml:space="preserve">
            <value>奇蹟</value>
          </data>
          <data name="global_txtAgentAccountType6" xml:space="preserve">
            <value>傳奇</value>
          </data>
          <data name="global_txtAgentAccountType7" xml:space="preserve">
            <value>至尊</value>
          </data>

          <data name="global_txtAgentAccountType1" xml:space="preserve">
            <value>太陽客戶</value>
          </data>
          <data name="global_txtAgentAccountType2" xml:space="preserve">
            <value>金太陽</value>
          </data>
          <data name="global_txtAgentAccountType3" xml:space="preserve">
            <value>非凡</value>
          </data>
          <data name="global_txtAgentAccountType4" xml:space="preserve">
            <value>至尊</value>
          </data>

        */

    }
}