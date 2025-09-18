module MyModule::LiveClassRSVP {
    use aptos_framework::signer;
    use std::vector;

    /// Struct representing a live class with RSVP tracking
    struct ClassSession has store, key {
        class_id: u64,           // Unique identifier for the class
        total_rsvps: u64,        // Total number of RSVPs
        max_capacity: u64,       // Maximum number of students allowed
        rsvp_list: vector<address>, // List of addresses that RSVP'd
        is_active: bool,         // Whether RSVP is still open
    }

    /// Error codes
    const E_CLASS_NOT_FOUND: u64 = 1;
    const E_CLASS_FULL: u64 = 2;
    const E_ALREADY_RSVP: u64 = 3;
    const E_CLASS_INACTIVE: u64 = 4;

    /// Function to create a new class session with maximum capacity
    public fun create_class_session(
        instructor: &signer, 
        class_id: u64, 
        max_capacity: u64
    ) {
        let class_session = ClassSession {
            class_id,
            total_rsvps: 0,
            max_capacity,
            rsvp_list: vector::empty<address>(),
            is_active: true,
        };
        move_to(instructor, class_session);
    }

    /// Function for students to RSVP to a class session
    public fun rsvp_to_class(
        student: &signer, 
        instructor_address: address
    ) acquires ClassSession {
        let student_addr = signer::address_of(student);
        let class_session = borrow_global_mut<ClassSession>(instructor_address);
        
        // Check if class is active
        assert!(class_session.is_active, E_CLASS_INACTIVE);
        
        // Check if class is full
        assert!(class_session.total_rsvps < class_session.max_capacity, E_CLASS_FULL);
        
        // Check if student already RSVP'd
        assert!(!vector::contains(&class_session.rsvp_list, &student_addr), E_ALREADY_RSVP);
        
        // Add student to RSVP list
        vector::push_back(&mut class_session.rsvp_list, student_addr);
        class_session.total_rsvps = class_session.total_rsvps + 1;
    }
}