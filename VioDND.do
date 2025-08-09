
***FAILED DND FOR DICTATORSHIP AND SEXUAL VIOLENCE YOU DID YOUR BEST


*****Import the data!
****This is the 2015/16 Malawi DHS microdataset 
use "C:\Users\USER\Documents\dhs\2016 15\MWIR7ADT\MWIR7AFL.DTA"



**************The name of some relevant variables 
*d102 number of control issues
*d104 experienced emotional violence
*d106 experience less "bad" physical violence
*d107 severe physical violence
*d108 sexual violence
*v010 birth year 
*sdist district
*********

***after and before
gen After = 1 if v010 >= 1994
replace After = 0 if After != 1
gen Before = After if After == 0
drop Before
gen Before = 1 if After == 0
replace Before = 0 if Before != 1
**come back to narrow the ages to a couple years before and after Kamuzu


***treatment and control 
gen Control = .
replace Control = 1 if sdist == 101 | sdist == 102 | sdist == 207
replace Control = 0 if Control != 1
gen Treat = 1 if Control == 0
replace Treat = 0 if Treat != 1



***use the weights
keep if d005 != .
gen weightDV = d005 / 1000000
svyset v021 [pweight=weightDV], strata(v022)
gen TreatAft = Treat * After


***run the difference in regression
svy: reg d106 After Treat TreatAft
*reg d106 After Treat TreatAft
*reg d102 After Treat TreatAft
*svy: reg d102 After Treat TreatAft

***Change parameters a little 
gen UrbTrt = 1 if sdist == 314 | sdist == 315 | sdist == 107 | sdist == 112
replace UrbTrt = 0 if UrbTrt != 1
gen UrbTrtAfter = UrbTrt * After
svy: reg d102 After UrbTrt UrbTrtAfter
svy: reg d107 After UrbTrt UrbTrtAfter
svy: reg d104 After UrbTrt UrbTrtAfter


****I also need to do a parallel trends assessment 
gen age1 = After * Treat
gen age2 = Before * Treat
syv: reg d106 After Before Tream age1 age2 if v010 < 1994


*******I like to do these last because I enjoy confounding myself 


**also
**add birth year dummies i.birthyearvariable / i.age
**you can also do cohort i.after
**also district fixed effects i.sdist
**be mindful of degrees of freedom 




****Also, placebo test
gen After_plac = v010 >= 2005
gen TreatAftPlac = After_plac * Treat
svy: reg d106 After_plac Treat TreatAftPlac
