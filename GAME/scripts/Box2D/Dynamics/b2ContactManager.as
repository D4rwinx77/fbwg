package Box2D.Dynamics
{
   import Box2D.Collision.Shapes.b2Shape;
   import Box2D.Collision.b2ContactPoint;
   import Box2D.Collision.b2Manifold;
   import Box2D.Collision.b2ManifoldPoint;
   import Box2D.Collision.b2PairCallback;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Dynamics.Contacts.b2Contact;
   import Box2D.Dynamics.Contacts.b2NullContact;
   
   public class b2ContactManager extends b2PairCallback
   {
      
      private static const s_evalCP:b2ContactPoint = new b2ContactPoint();
      
      public var m_world:b2World;
      
      public var m_nullContact:b2NullContact = new b2NullContact();
      
      public var m_destroyImmediate:Boolean;
      
      public function b2ContactManager()
      {
         super();
         this.m_world = null;
         this.m_destroyImmediate = false;
      }
      
      override public function PairAdded(param1:*, param2:*) : *
      {
         var _loc3_:b2Shape = param1 as b2Shape;
         var _loc4_:b2Shape = param2 as b2Shape;
         var _loc5_:b2Body = _loc3_.m_body;
         var _loc6_:b2Body = _loc4_.m_body;
         if(_loc5_.IsStatic() && _loc6_.IsStatic())
         {
            return this.m_nullContact;
         }
         if(_loc3_.m_body == _loc4_.m_body)
         {
            return this.m_nullContact;
         }
         if(_loc6_.IsConnected(_loc5_))
         {
            return this.m_nullContact;
         }
         if(this.m_world.m_contactFilter != null && this.m_world.m_contactFilter.ShouldCollide(_loc3_,_loc4_) == false)
         {
            return this.m_nullContact;
         }
         var _loc7_:b2Contact = b2Contact.Create(_loc3_,_loc4_,this.m_world.m_blockAllocator);
         if(_loc7_ == null)
         {
            return this.m_nullContact;
         }
         _loc3_ = _loc7_.m_shape1;
         _loc4_ = _loc7_.m_shape2;
         _loc5_ = _loc3_.m_body;
         _loc6_ = _loc4_.m_body;
         _loc7_.m_prev = null;
         _loc7_.m_next = this.m_world.m_contactList;
         if(this.m_world.m_contactList != null)
         {
            this.m_world.m_contactList.m_prev = _loc7_;
         }
         this.m_world.m_contactList = _loc7_;
         _loc7_.m_node1.contact = _loc7_;
         _loc7_.m_node1.other = _loc6_;
         _loc7_.m_node1.prev = null;
         _loc7_.m_node1.next = _loc5_.m_contactList;
         if(_loc5_.m_contactList != null)
         {
            _loc5_.m_contactList.prev = _loc7_.m_node1;
         }
         _loc5_.m_contactList = _loc7_.m_node1;
         _loc7_.m_node2.contact = _loc7_;
         _loc7_.m_node2.other = _loc5_;
         _loc7_.m_node2.prev = null;
         _loc7_.m_node2.next = _loc6_.m_contactList;
         if(_loc6_.m_contactList != null)
         {
            _loc6_.m_contactList.prev = _loc7_.m_node2;
         }
         _loc6_.m_contactList = _loc7_.m_node2;
         ++this.m_world.m_contactCount;
         return _loc7_;
      }
      
      override public function PairRemoved(param1:*, param2:*, param3:*) : void
      {
         if(param3 == null)
         {
            return;
         }
         var _loc4_:b2Contact = param3 as b2Contact;
         if(_loc4_ == this.m_nullContact)
         {
            return;
         }
         this.Destroy(_loc4_);
      }
      
      public function Destroy(param1:b2Contact) : void
      {
         var _loc2_:b2Body = null;
         var _loc3_:b2Body = null;
         var _loc4_:Array = null;
         var _loc5_:b2ContactPoint = null;
         var _loc6_:int = 0;
         var _loc7_:b2Manifold = null;
         var _loc8_:int = 0;
         var _loc9_:b2ManifoldPoint = null;
         var _loc10_:b2Vec2 = null;
         var _loc11_:b2Vec2 = null;
         var _loc12_:b2Shape = param1.m_shape1;
         var _loc13_:b2Shape = param1.m_shape2;
         var _loc14_:int = param1.m_manifoldCount;
         if(_loc14_ > 0 && Boolean(this.m_world.m_contactListener))
         {
            _loc2_ = _loc12_.m_body;
            _loc3_ = _loc13_.m_body;
            _loc4_ = param1.GetManifolds();
            _loc5_ = s_evalCP;
            _loc5_.shape1 = param1.m_shape1;
            _loc5_.shape2 = param1.m_shape2;
            _loc5_.friction = param1.m_friction;
            _loc5_.restitution = param1.m_restitution;
            _loc6_ = 0;
            while(_loc6_ < _loc14_)
            {
               _loc7_ = _loc4_[_loc6_];
               _loc5_.normal.SetV(_loc7_.normal);
               _loc8_ = 0;
               while(_loc8_ < _loc7_.pointCount)
               {
                  _loc9_ = _loc7_.points[_loc8_];
                  _loc5_.position = _loc2_.GetWorldPoint(_loc9_.localPoint1);
                  _loc10_ = _loc2_.GetLinearVelocityFromLocalPoint(_loc9_.localPoint1);
                  _loc11_ = _loc3_.GetLinearVelocityFromLocalPoint(_loc9_.localPoint2);
                  _loc5_.velocity.Set(_loc11_.x - _loc10_.x,_loc11_.y - _loc10_.y);
                  _loc5_.separation = _loc9_.separation;
                  _loc5_.id.key = _loc9_.id._key;
                  this.m_world.m_contactListener.Remove(_loc5_);
                  _loc8_++;
               }
               _loc6_++;
            }
         }
         if(param1.m_prev)
         {
            param1.m_prev.m_next = param1.m_next;
         }
         if(param1.m_next)
         {
            param1.m_next.m_prev = param1.m_prev;
         }
         if(param1 == this.m_world.m_contactList)
         {
            this.m_world.m_contactList = param1.m_next;
         }
         var _loc15_:b2Body = _loc12_.m_body;
         var _loc16_:b2Body = _loc13_.m_body;
         if(param1.m_node1.prev)
         {
            param1.m_node1.prev.next = param1.m_node1.next;
         }
         if(param1.m_node1.next)
         {
            param1.m_node1.next.prev = param1.m_node1.prev;
         }
         if(param1.m_node1 == _loc15_.m_contactList)
         {
            _loc15_.m_contactList = param1.m_node1.next;
         }
         if(param1.m_node2.prev)
         {
            param1.m_node2.prev.next = param1.m_node2.next;
         }
         if(param1.m_node2.next)
         {
            param1.m_node2.next.prev = param1.m_node2.prev;
         }
         if(param1.m_node2 == _loc16_.m_contactList)
         {
            _loc16_.m_contactList = param1.m_node2.next;
         }
         b2Contact.Destroy(param1,this.m_world.m_blockAllocator);
         --this.m_world.m_contactCount;
      }
      
      public function Collide() : void
      {
         var _loc1_:b2Body = null;
         var _loc2_:b2Body = null;
         var _loc3_:b2Contact = this.m_world.m_contactList;
         while(_loc3_)
         {
            _loc1_ = _loc3_.m_shape1.m_body;
            _loc2_ = _loc3_.m_shape2.m_body;
            if(!(_loc1_.IsSleeping() && _loc2_.IsSleeping()))
            {
               _loc3_.Update(this.m_world.m_contactListener);
            }
            _loc3_ = _loc3_.m_next;
         }
      }
   }
}

