using SMSEngine.Models;
using System;
using System.Collections.Generic;

namespace SMSEngine {

    public class LanguagePriorityComparer : IComparer<string> {

        // Because the class implements IComparer, it must define a
        // Compare method. The method returns a signed integer that indicates
        // whether s1 > s2 (return is greater than 0), s1 < s2 (return is negative),
        // or s1 equals s2 (return value is 0). This Compare method compares strings.
        public int Compare(string s1, string s2) {
            s1 = s1.Replace("-", "_");
            s2 = s2.Replace("-", "_");
            var t1 = Enum.Parse(typeof(LangListOld), s1);
            var t2 = Enum.Parse(typeof(LangListOld), s2);
            return ((int)(t2)).CompareTo((int)(t1));
        }
    }
}