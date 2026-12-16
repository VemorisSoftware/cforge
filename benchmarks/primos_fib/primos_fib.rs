fn fib(n:i64)->i64{if n<2{n}else{fib(n-1)+fib(n-2)}}
fn main(){let mut cantidad=0i64;let mut c=2i64;while c<=200000{let mut d=2i64;let mut p=true;while d*d<=c&&p{if c%d==0{p=false;}d+=1;}if p{cantidad+=1;}c+=1;}println!("{}",cantidad);println!("{}",fib(30));}
