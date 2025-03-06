jsoniq version "3.0";
module namespace mm = "ha1lib.jq";
import module namespace file = "http://expath.org/ns/file";
import module namespace math = "http://www.w3.org/2005/xpath-functions/math";
import module namespace r= "http://zorba.io/modules/random";
declare namespace ann = "http://zorba.io/annotations";
import module namespace sctx = "http://zorba.io/modules/sctx";
import module namespace fetch = "http://zorba.io/modules/fetch";
(: import module namespace dgal = "http://dgms.io/modules/analytics";

import module namespace coll = "http://repository.vsnet.gmu.edu/config/collection.jq";
:)

declare function mm:stusatClPre($ssn, $cl, $univDB) {
  let $class := $univDB.tables.class[]
  return every $c in $class satisfies if ($c.class = $cl) then mm:stSatCoursePre($ssn, $c.dcode, $c.cno, $univDB) else true
};

declare function mm:stSatCoursePre($ssn, $dcode, $cno, $univDB) {
  let $prereq := $univDB.tables.prereq[],
      $transcript := $univDB.tables.transcript[]
  return (every $p in $prereq satisfies if ($p.dcode = $dcode and $p.cno = $cno)
    then some $t in $transcript satisfies ($t.ssn = $ssn and $t.dcode = $p.pcode and $t.cno = $p.pno and ($t.grade = "A" or $t.grade = "B"))
    else true)
};

declare function mm:ha1($univDB) {
  let $department := $univDB.tables.department[],
      $course := $univDB.tables.course[],
      $prereq := $univDB.tables.prereq[],
      $class := $univDB.tables.class[],
      $faculty := $univDB.tables.faculty[],
      $student := $univDB.tables.student[],
      $enrollment := $univDB.tables.enrollment[],
      $transcript := $univDB.tables.transcript[]

  let $boolQuery_a := some $t in $transcript
                      satisfies $t.ssn = 82 and $t.dcode = "CS" and $t.cno = 530

  let $boolQuery_b := some $t in $transcript
                      satisfies ($t.dcode = "CS" and $t.cno = 530 and
                      (some $s in $student
                        satisfies ($s.ssn = $t.ssn and $s.name = "John Smith")))

  let $boolQuery_c := every $s in $student
                      satisfies
                      if ($s.name = "John Smith") then
                        some $t in $transcript
                        satisfies $t.dcode = "CS" and $t.cno = 530 and $t.ssn = $s.ssn else true
  let $is_enrolled := some $e in $enrollment
  satisfies $e.ssn = 82
  let $ssn_82_enrollments := $enrollment[$$.ssn = 82]
  let $all_prereqs_satisfied := every $e in $ssn_82_enrollments
  satisfies mm:stusatClPre(82, $e.class, $univDB)
  let $has_failing_grade := some $t in $transcript
  satisfies ($t.ssn = 82 and not($t.grade = "A" or $t.grade = "B"))  
  
  let $pre := [for $p in $prereq, $c in $class, $e in $enrollment ,$s in $student
  where $s.ssn eq 82 and $s.ssn eq $e.ssn and $e.class eq $c.class and $c.dcode eq $p.dcode and $c.cno eq $p.cno
  return {"ssn":$e.ssn,"pcode":$p.pcode,"pno":$p.pno }]
  let $q1 := (not exists($transcript) and not exists($student))
  let $q2 := some $s in $student satisfies $s.ssn eq 82
  let $pre := [for $c in $class, $e in $enrollment, $p in $prereq where $e.ssn eq 82 and $c.class eq $e.class and $c.dcode eq $p.dcode and $c.cno eq $p.cno
  return 
    {  {"ssn": $e.ssn,"pcode":$p.pcode ,"pno":$p.pno} }
    ]
let $q3 := every $p in $pre
satisfies (some $t in $transcript
          satisfies $t.dcode eq $p.pcode and $t.cno eq $p.pno and ($t.grade eq "A" or $t.grade eq "B"))
let $q4 := q1 or (q2 and q3)
let $boolQuery_d :=  some $t in $transcript,$p in $pre
satisfies $t.ssn eq 82 and ($t.grade eq "A" or $t.grade eq "B") and ($t.dcode eq $p.pcode and $t.cno eq $p.pno)
let $boolQuery_d := if (empty($student) and empty($transcript))
                    then false
                    else ((some $s in $student
                          satisfies $s.ssn eq 82 ) and $q3)
let $boolQuery_d := not(empty($student) and  empty($transcript)) and (some $s in $student
                                                                      satisfies $s.ssn eq 82 ) and
              (every $p in 
                  (for $c in $class, $e in $enrollment,$p in $prereq where 
                   $e.ssn=82 and  $c.class eq $e.class and $e.class and $c.dcode eq $p.dcode and $c.cno eq $p.cno
                   return 
                   {"ssn":$e.ssn,"pcode":$p.pcode,"pno":$p.pno})
                   satisfies 
                   (some $t in $transcript
                   satisfies $t.ssn eq $p.ssn and $t.dcode eq $p.pcode and $t.cno eq $p.pno and ($t.grade eq "A" or $t.grade eq"B")))
  
  
  let $boolQuery_e := every $s in $student
                      satisfies every $e in $enrollment
                        satisfies if ($e.ssn = $s.ssn) then mm:stusatClPre($s.ssn, $e.class, $univDB)
                        else true

  let $boolQuery_f := every $s in $student
                      satisfies if ($s.major = "CS") then every $e in $enrollment
                        satisfies if ($e.ssn = $s.ssn) then mm:stusatClPre($s.ssn, $e.class, $univDB)
                                  else true
                                 else true

  let $boolQuery_g := some $s in $student
                      satisfies ($s.name = "John Smith" and (some $e in $enrollment
                                                            satisfies ($e.ssn = $s.ssn and mm:stusatClPre($s.ssn, $e.class, $univDB))))

  let $boolQuery_h := some $c in $course
                      satisfies not(some $p in $prereq
                        satisfies $p.dcode = $c.dcode and $p.cno = $c.cno)

  let $boolQuery_i := every $c in $class
                      satisfies some $p in $prereq
                        satisfies $p.dcode = $c.dcode and $p.cno = $c.cno

  let $boolQuery_j := some $s in $student
                      satisfies every $t in $transcript
                        satisfies if ($t.ssn = $s.ssn)
                                  then ($t.grade = "A" or $t.grade = "B")
                                  else true

  let $boolQuery_k := every $e in $enrollment
                      satisfies every $c in $class
                        satisfies every $f in $faculty
                          satisfies if ($e.class = $c.class and $c.instr = $f.ssn and $f.name = "Brodsky")
                                    then some $s in $student
                                    satisfies $s.ssn = $e.ssn and $s.major = "CS"
                                    else true

  let $boolQuery_l := some $e in $enrollment
                      satisfies some $c in $class
                        satisfies some $f in $faculty
                          satisfies some $s in $student
                            satisfies $e.class = $c.class and $c.instr = $f.ssn and $f.name = "Brodsky" and $s.ssn = $e.ssn and $s.major = "CS"

  let $dataQuery_a := [for $t in $transcript, $s in $student
                      where $t.dcode = "CS" and $t.cno = 530 and $t.ssn = $s.ssn
                      order by $s.ssn return $s]

  let $dataQuery_b := [for $t in $transcript, $s in $student
                      where $t.dcode = "CS" and $t.cno = 530 and $t.ssn = $s.ssn and $s.name = "John"
                      order by $s.ssn return $s]

  let $dataQuery_c := [for $s in $student 
                      where every $e in $enrollment
                      satisfies if ($e.ssn = $s.ssn)
                                then mm:stusatClPre($s.ssn, $e.class, $univDB)
                                else true
                      order by $s.ssn return $s]

  let $dataQuery_d := [for $s in $student
                      where some $e in $enrollment
                      satisfies $e.ssn = $s.ssn and not(mm:stusatClPre($s.ssn, $e.class, $univDB))
                      order by $s.ssn
                      return $s]

  let $dataQuery_e := [for $s in $student
                      where $s.name = "John" and (some $e in $enrollment
                                                  satisfies ($e.ssn = $s.ssn and not(mm:stusatClPre($s.ssn, $e.class, $univDB))))
                      order by $s.ssn
                      return $s]

  let $dataQuery_f := [for $c in $course
                      where not(some $p in $prereq
                                satisfies $p.dcode = $c.dcode and $p.cno = $c.cno)
                      order by $c.dcode, $c.cno
                      return {"dcode": $c.dcode, "cno": $c.cno}]

  let $dataQuery_g := [for $c in $course
                      where some $p in $prereq
                      satisfies $p.dcode = $c.dcode and $p.cno = $c.cno
                      order by $c.dcode, $c.cno
                      return {"dcode": $c.dcode, "cno": $c.cno}]

  let $dataQuery_h := [for $c in $class
                      where some $p in $prereq
                      satisfies $p.dcode = $c.dcode and $p.cno = $c.cno
                      order by $c.class
                      return $c]

  let $dataQuery_i := [for $s in $student
                      where every $t in $transcript
                      satisfies
                        if ($t.ssn = $s.ssn)
                        then ($t.grade = "A" or $t.grade = "B")
                        else true
                        order by $s.ssn
                        return $s]

  let $dataQuery_j := [for $s in $student, $e in $enrollment, $c in $class, $f in $faculty
                      where $s.major = "CS" and $s.ssn = $e.ssn and $e.class = $c.class and $c.instr = $f.ssn and $f.name = "Brodsky"
                      order by $s.ssn
                      return $s]

  return {
    boolQuery_a: $boolQuery_a,
    boolQuery_b: $boolQuery_b,
    boolQuery_c: $boolQuery_c,
    boolQuery_d: $boolQuery_d,
    boolQuery_e: $boolQuery_e,
    boolQuery_f: $boolQuery_f,
    boolQuery_g: $boolQuery_g,
    boolQuery_h: $boolQuery_h,
    boolQuery_i: $boolQuery_i,
    boolQuery_j: $boolQuery_j,
    boolQuery_k: $boolQuery_k,
    boolQuery_l: $boolQuery_l,
    dataQuery_a: $dataQuery_a,
    dataQuery_b: $dataQuery_b,
    dataQuery_c: $dataQuery_c,
    dataQuery_d: $dataQuery_d,
    dataQuery_e: $dataQuery_e,
    dataQuery_f: $dataQuery_f,
    dataQuery_g: $dataQuery_g,
    dataQuery_h: $dataQuery_h,
    dataQuery_i: $dataQuery_i,
    dataQuery_j: $dataQuery_j
  }
};