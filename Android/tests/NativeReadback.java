package com.privatezero.stadiumpad;
import java.util.*;import static com.privatezero.stadiumpad.Data.*;
/** Native controller target tables are sets; retain every ID and unknown field. */
final class NativeReadback {
 static Object canonical(byte[] bytes)throws Exception{
  Object v=MP.decode(bytes);Object e=get(v,"cg__","entt");List<Object> targets=arr(get(e,"trgs")),index=arr(get(e,"ctm_","stid"));
  Set<Integer> ids=new HashSet<>();for(Object target:targets)require(get(target,"id__") instanceof Number&&ids.add(n(get(target,"id__"))),"Ambiguous target table; no equivalence claimed");
  Set<Integer> indexed=new HashSet<>();for(Object id:index)require(id instanceof Number&&indexed.add(n(id)),"Ambiguous target index; no equivalence claimed");
  require(ids.equals(indexed),"Target index/table differ; no equivalence claimed");
  targets.sort(Comparator.comparingInt(t->n(get(t,"id__"))));index.sort(Comparator.comparingInt(Data::n));return v;
 }
 static boolean equivalent(byte[] before,byte[] after)throws Exception{return canonical(before).equals(canonical(after));}
}
