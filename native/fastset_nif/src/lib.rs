use rustler::NifStruct;
use std::collections::HashSet;

#[derive(NifStruct)]
#[module = "FastSetNif.Set"]
struct Set {
    data: Vec<String>,
}

impl Set {
    fn new() -> Self {
        Set {
            data: Vec::new(),
        }
    }

    fn add(&self, element: String) -> Set {
        let mut new_data = self.data.clone();
        if !new_data.contains(&element) {
            new_data.push(element);
        }
        Set { data: new_data }
    }

    fn contains(&self, element: &str) -> bool {
        self.data.contains(&element.to_string())
    }

    fn len(&self) -> usize {
        self.data.len()
    }

    fn to_vec(&self) -> Vec<String> {
        self.data.clone()
    }

    fn union(&self, other: &Set) -> Set {
        let mut set1: HashSet<String> = self.data.iter().cloned().collect();
        let set2: HashSet<String> = other.data.iter().cloned().collect();
        set1.extend(set2);
        Set { data: set1.into_iter().collect() }
    }

    fn intersection(&self, other: &Set) -> Set {
        let set1: HashSet<String> = self.data.iter().cloned().collect();
        let set2: HashSet<String> = other.data.iter().cloned().collect();
        let result: HashSet<String> = set1.intersection(&set2).cloned().collect();
        Set { data: result.into_iter().collect() }
    }

    fn difference(&self, other: &Set) -> Set {
        let set1: HashSet<String> = self.data.iter().cloned().collect();
        let set2: HashSet<String> = other.data.iter().cloned().collect();
        let result: HashSet<String> = set1.difference(&set2).cloned().collect();
        Set { data: result.into_iter().collect() }
    }
}

#[rustler::nif]
fn new() -> Set {
    Set::new()
}

#[rustler::nif]
fn add(set: Set, element: String) -> Set {
    set.add(element)
}

// #[rustler::nif]
// fn member(set: Set, element: String) -> bool {
//     set.contains(&element)
// }

#[rustler::nif]
fn size(set: Set) -> usize {
    set.len()
}

#[rustler::nif]
fn to_list(set: Set) -> Vec<String> {
    set.to_vec()
}

#[rustler::nif]
fn union(set1: Set, set2: Set) -> Set {
    set1.union(&set2)
}

#[rustler::nif]
fn intersection(set1: Set, set2: Set) -> Set {
    set1.intersection(&set2)
}

#[rustler::nif]
fn difference(set1: Set, set2: Set) -> Set {
    set1.difference(&set2)
}

rustler::init!("Elixir.FastSetNif");
