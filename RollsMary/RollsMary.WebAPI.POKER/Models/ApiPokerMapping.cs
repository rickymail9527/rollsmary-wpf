using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.POKER.Models {
    public class ApiPokerMapping {
        private static List<Mapping> __lst = new List<Mapping>();
        static ApiPokerMapping() {
            __lst.Add(new Mapping() { MappingKey = "GameType", SunerpOption = "DAILY", PokerOption = "X", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "GameType", SunerpOption = "COMPERTITION", PokerOption = "O", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "PENDING", PokerOption = "X", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "OPEN", PokerOption = "O", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "FINISHED", PokerOption = "O", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage2", SunerpOption = "PENDING", PokerOption = "", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage2", SunerpOption = "OPEN", PokerOption = "", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage2", SunerpOption = "FINISHED", PokerOption = "O", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyJoin", SunerpOption = "PUBLIC", PokerOption = "public", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyJoin", SunerpOption = "MEMBER", PokerOption = "member", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyJoin", SunerpOption = "TEAM", PokerOption = "team", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyJoin", SunerpOption = "INVITED", PokerOption = "invited", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyView", SunerpOption = "PUBLIC", PokerOption = "public", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyView", SunerpOption = "MEMBER", PokerOption = "member", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyView", SunerpOption = "TEAM", PokerOption = "team", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "PrivacyView", SunerpOption = "INVITED", PokerOption = "invited", TableName = "PokerTran" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "INVITE", PokerOption = "I", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "PENDING", PokerOption = "A", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "REJECT", PokerOption = "R", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "ACTIVE", PokerOption = "O", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "TERM", PokerOption = "X", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "WAITING", PokerOption = "W", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "RecStage", SunerpOption = "CONFIRM", PokerOption = "C", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "IsOwner", SunerpOption = "Y", PokerOption = "O", TableName = "PokerTranAgent" });
            __lst.Add(new Mapping() { MappingKey = "IsOwner", SunerpOption = "N", PokerOption = "X", TableName = "PokerTranAgent" });

        }

        public static List<Mapping> Mappings { get { return __lst; } }

        public object ReturnToPokerOption(string mappingKey, string sunerpOption, string tableName) {

            var __option = Mappings.Where(x => x.MappingKey == mappingKey && x.SunerpOption == sunerpOption && x.TableName == tableName).FirstOrDefault();
            if (__option != null) {
                return __option.PokerOption;
            } else {
                return "";
            }
        }


        public object ReturnToSunerpOption(string mappingKey, string pokerOption, string tableName) {

            var __option = Mappings.Where(x => x.MappingKey == mappingKey && x.PokerOption == pokerOption && x.TableName == tableName).FirstOrDefault();
            if (__option != null) {
                return __option.SunerpOption;
            } else {
                return "";
            }
        }

        public object ReturnToSunerpOption(string mappingKey, string mappingKey2, string pokerOption, string pokerOption2, string tableName) {

            var __option1 = Mappings.Where(x => x.MappingKey == mappingKey && x.PokerOption == pokerOption && x.TableName == tableName);
            var __option2 = Mappings.Where(x => x.MappingKey == mappingKey2 && x.PokerOption == pokerOption2 && x.TableName == tableName);

            if (__option1 != null && __option2 != null) {
                var __commonOption = __option1.Where(x => __option2.Any(y => y.SunerpOption == x.SunerpOption)).ToList().FirstOrDefault();
                if (__commonOption != null) {
                    return __commonOption.SunerpOption;
                } else {
                    return "";
                }

            } else {
                return "";
            }
        }
    }

    public class Mapping {
        public string SunerpOption { get; set; }
        public string PokerOption { get; set; }
        public string MappingKey { get; set; }
        public string TableName { get; set; }
    }
}
