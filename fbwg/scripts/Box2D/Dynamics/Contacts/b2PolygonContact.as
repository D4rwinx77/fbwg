package Box2D.Dynamics.Contacts
{
   import Box2D.Collision.Shapes.b2PolygonShape;
   import Box2D.Collision.Shapes.b2Shape;
   import Box2D.Collision.b2Collision;
   import Box2D.Collision.b2ContactPoint;
   import Box2D.Collision.b2Manifold;
   import Box2D.Collision.b2ManifoldPoint;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2ContactListener;
   
   public class b2PolygonContact extends b2Contact
   {
      
      private static const s_evalCP:b2ContactPoint = new b2ContactPoint();
      
      private var m0:b2Manifold = new b2Manifold();
      
      private var m_manifolds:Array = [new b2Manifold()];
      
      public var m_manifold:b2Manifold;
      
      public function b2PolygonContact(param1:b2Shape, param2:b2Shape)
      {
         super(param1,param2);
         this.m_manifold = this.m_manifolds[0];
         this.m_manifold.pointCount = 0;
      }
      
      public static function Create(param1:b2Shape, param2:b2Shape, param3:*) : b2Contact
      {
         return new b2PolygonContact(param1,param2);
      }
      
      public static function Destroy(param1:b2Contact, param2:*) : void
      {
      }
      
      override public function Evaluate(param1:b2ContactListener) : void
      {
         var _loc2_:b2Vec2 = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2ManifoldPoint = null;
         var _loc5_:b2ContactPoint = null;
         var _loc6_:int = 0;
         var _loc7_:b2ManifoldPoint = null;
         var _loc8_:Boolean = false;
         var _loc9_:uint = 0;
         var _loc10_:int = 0;
         var _loc11_:b2Body = m_shape1.m_body;
         var _loc12_:b2Body = m_shape2.m_body;
         this.m0.Set(this.m_manifold);
         b2Collision.b2CollidePolygons(this.m_manifold,m_shape1 as b2PolygonShape,_loc11_.m_xf,m_shape2 as b2PolygonShape,_loc12_.m_xf);
         var _loc13_:Array = [false,false];
         _loc5_ = s_evalCP;
         _loc5_.shape1 = m_shape1;
         _loc5_.shape2 = m_shape2;
         _loc5_.friction = m_friction;
         _loc5_.restitution = m_restitution;
         if(this.m_manifold.pointCount > 0)
         {
            _loc6_ = 0;
            while(_loc6_ < this.m_manifold.pointCount)
            {
               _loc7_ = this.m_manifold.points[_loc6_];
               _loc7_.normalImpulse = 0;
               _loc7_.tangentImpulse = 0;
               _loc8_ = false;
               _loc9_ = _loc7_.id._key;
               _loc10_ = 0;
               while(_loc10_ < this.m0.pointCount)
               {
                  if(_loc13_[_loc10_] != true)
                  {
                     _loc4_ = this.m0.points[_loc10_];
                     if(_loc4_.id._key == _loc9_)
                     {
                        _loc13_[_loc10_] = true;
                        _loc7_.normalImpulse = _loc4_.normalImpulse;
                        _loc7_.tangentImpulse = _loc4_.tangentImpulse;
                        _loc8_ = true;
                        if(param1 != null)
                        {
                           _loc5_.position = _loc11_.GetWorldPoint(_loc7_.localPoint1);
                           _loc2_ = _loc11_.GetLinearVelocityFromLocalPoint(_loc7_.localPoint1);
                           _loc3_ = _loc12_.GetLinearVelocityFromLocalPoint(_loc7_.localPoint2);
                           _loc5_.velocity.Set(_loc3_.x - _loc2_.x,_loc3_.y - _loc2_.y);
                           _loc5_.normal.SetV(this.m_manifold.normal);
                           _loc5_.separation = _loc7_.separation;
                           _loc5_.id.key = _loc9_;
                           param1.Persist(_loc5_);
                        }
                        break;
                     }
                  }
                  _loc10_++;
               }
               if(_loc8_ == false && param1 != null)
               {
                  _loc5_.position = _loc11_.GetWorldPoint(_loc7_.localPoint1);
                  _loc2_ = _loc11_.GetLinearVelocityFromLocalPoint(_loc7_.localPoint1);
                  _loc3_ = _loc12_.GetLinearVelocityFromLocalPoint(_loc7_.localPoint2);
                  _loc5_.velocity.Set(_loc3_.x - _loc2_.x,_loc3_.y - _loc2_.y);
                  _loc5_.normal.SetV(this.m_manifold.normal);
                  _loc5_.separation = _loc7_.separation;
                  _loc5_.id.key = _loc9_;
                  param1.Add(_loc5_);
               }
               _loc6_++;
            }
            m_manifoldCount = 1;
         }
         else
         {
            m_manifoldCount = 0;
         }
         if(param1 == null)
         {
            return;
         }
         _loc6_ = 0;
         while(_loc6_ < this.m0.pointCount)
         {
            if(!_loc13_[_loc6_])
            {
               _loc4_ = this.m0.points[_loc6_];
               _loc5_.position = _loc11_.GetWorldPoint(_loc4_.localPoint1);
               _loc2_ = _loc11_.GetLinearVelocityFromLocalPoint(_loc4_.localPoint1);
               _loc3_ = _loc12_.GetLinearVelocityFromLocalPoint(_loc4_.localPoint2);
               _loc5_.velocity.Set(_loc3_.x - _loc2_.x,_loc3_.y - _loc2_.y);
               _loc5_.normal.SetV(this.m0.normal);
               _loc5_.separation = _loc4_.separation;
               _loc5_.id.key = _loc4_.id._key;
               param1.Remove(_loc5_);
            }
            _loc6_++;
         }
      }
      
      override public function GetManifolds() : Array
      {
         return this.m_manifolds;
      }
   }
}

